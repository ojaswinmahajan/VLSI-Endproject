#!/usr/bin/env python3
"""Build an R+C post-layout netlist from Magic's own extraction files.

Magic 8.3's `ext2spice extresist on` is unreliable on these cells: it drops
transistors whose nets were split into resistor networks and writes zero
junction areas on the split nets.  `extresist` itself (the .res.ext file) is
fine, so this script does the final merge that ext2spice should have done:

  <cell>_flatC.spice   plain extraction of the flattened cell (all devices,
                       junction areas, every capacitance incl. coupling)
  <cell>_flat.res.ext  extresist output: which nets were split, the resistor
                       network of each, the capacitance share of each piece,
                       and which piece every transistor terminal touches

Output: the plain netlist with
  * every split net replaced by its resistor network (R lines, ohms),
  * each transistor terminal moved onto the piece it really touches,
  * each capacitor of a split net shared over its pieces in proportion to
    the piece capacitances Magic computed (totals are unchanged; coupling
    capacitors stay coupling capacitors).

Port and label names: extresist renames a split net to its pieces, so a
name such as "out" or "s0" would vanish.  The piece nearest to the label of
that name (from the flattened layout <cell>_flat.mag) takes the name back.
Other labels on the same net (Magic "equiv" names, e.g. dff_4/d = s0) are
kept as 1 milliohm links to the piece nearest to their label, so every name
that exists in the layout can still be probed.

usage: rcmerge.py <cell>_flatC.spice <cell>_flat.res.ext <cell>_flat.mag <cell>_flat.ext out.spice
"""
import re, sys
from collections import defaultdict

cpath, rpath, mpath, epath, opath = sys.argv[1:6]

def nb(n):                      # net name without Magic's '#'
    return n.replace('#', '')

def base(n):                    # piece name -> net name
    return re.sub(r'\.(t|n|a)\d+$', '', n).replace('#', '')

# ---- plain netlist -------------------------------------------------------
head, mdev, caps = [], [], []
cur = None
for ln in open(cpath):
    ln = ln.rstrip('\n')
    if ln.startswith('M'):
        t = ln.split()
        cur = {'name': t[0], 'd': t[1], 'g': t[2], 's': t[3], 'b': t[4],
               'type': t[5], 'rest': t[6:], 'cont': []}
        mdev.append(cur)
    elif ln.startswith('+') and cur is not None:
        cur['cont'].append(ln)
    elif ln.startswith('C'):
        t = ln.split()
        caps.append((t[1], t[2], t[3]))
        cur = None
    else:
        cur = None
        if not mdev:
            head.append(ln)

# ---- extresist output ----------------------------------------------------
killed, pieces, res, rfets, where = set(), defaultdict(list), [], [], {}
# The file is a list of blocks, one per extracted net: "killnode" (only when
# the net loses its name) or directly the first "rnode", then its rnodes,
# then its resistors.  A port net keeps its name as one of its pieces.
cur, ren, prev = None, {}, 'scale'
for ln in open(rpath):
    t = ln.split()
    if not t:
        continue
    q = re.findall(r'"([^"]*)"', ln)
    if t[0] == 'rnode' and prev in ('resist', 'fet', 'scale'):
        cur, ren = base(q[0]), {}
        killed.add(cur)
    prev = t[0]
    if t[0] == 'killnode':
        cur, ren = nb(q[0]), {}
        killed.add(cur)
    elif t[0] == 'rnode':
        rest = ln.split('"')[2].split()
        name = q[0]
        # Inside the block of split net `cur`, a piece can carry the name of
        # whatever label sits at that spot, even one on another layer and
        # another net (e.g. "Vdd" under a metal4 route).  Every piece in the
        # block belongs to `cur`, so rename such pieces "<net>.aN".
        if base(name) != cur:
            ren[name] = f'{cur}.a{len(ren)}'
            name = ren[name]
        pieces[cur].append((name, float(rest[1])))
        where[name] = (float(rest[2]), float(rest[3]))
    elif t[0] == 'resist':
        a, b = ren.get(q[0], q[0]), ren.get(q[1], q[1])
        assert base(a) == cur and base(b) == cur, ln
        res.append((a, b, float(ln.split('"')[4])))
    elif t[0] == 'fet':
        nums = ln.split('"')[0].split()
        # fet type xl yb xh yt area perim "sub" "gate" gl ga "t1" l1 a1 "t2" l2 a2
        after = [x.split() for x in ln.split('"')[2::2]]
        rfets.append({'type': nums[1], 'sub': q[0], 'g': q[1], 't1': q[2],
                      't2': q[3], 'w': int(after[2][0]),
                      'xy': ((int(nums[2]) + int(nums[4])) / 2, (int(nums[3]) + int(nums[5])) / 2)})

# Magic sometimes leaves a terminal on the whole (split) net name although it
# created a piece for it at the transistor.  Put such a terminal on the
# piece of that net that lies closest to the transistor.
used = {f[k] for f in rfets for k in ('g', 't1', 't2')}
fixed_terms = 0
for f in rfets:
    for k in ('g', 't1', 't2'):
        if nb(f[k]) in killed:
            cand = [p for p, _ in pieces[nb(f[k])]]
            d = lambda p: ((where[p][0] - f['xy'][0]) ** 2 + (where[p][1] - f['xy'][1]) ** 2, p in used)
            f[k] = min(cand, key=d)
            used.add(f[k]); fixed_terms += 1

missing = killed - set(pieces)
if missing:
    sys.exit(f'split nets without pieces: {sorted(missing)[:5]}')

# ---- match every transistor to its extresist line -----------------------
pool = defaultdict(list)
for f in rfets:
    key = (f['type'], base(f['g']), tuple(sorted((base(f['t1']), base(f['t2'])))), f['w'])
    pool[key].append(f)
for m in mdev:
    w = int(re.search(r'w=(\d+)', ' '.join(m['rest'])).group(1))
    key = (m['type'], nb(m['g']), tuple(sorted((nb(m['d']), nb(m['s'])))), w)
    if not pool[key]:
        sys.exit(f'no extresist match for {m["name"]} {key}')
    f = pool[key].pop()
    m['g'] = f['g'] if nb(m['g']) in killed else m['g']
    t1, t2 = f['t1'], f['t2']
    if base(t1) != nb(m['d']):
        t1, t2 = t2, t1
    if nb(m['d']) in killed:
        m['d'] = t1
    if nb(m['s']) in killed:
        m['s'] = t2
    for k in ('g', 'd', 's'):           # a split net must never be used whole
        assert nb(m[k]) not in killed, (m['name'], m[k])
left = sum(len(v) for v in pool.values())
if left:
    sys.exit(f'{left} extresist transistors unmatched')

# ---- capacitors: share split-net capacitance over the pieces -------------
def weights(n):
    if nb(n) not in killed:
        return [(n, 1.0)]
    ps = pieces[nb(n)]
    tot = sum(c for _, c in ps)
    if tot <= 0:
        return [(p, 1.0 / len(ps)) for p, _ in ps]
    return [(p, c / tot) for p, c in ps if c > 0]

def fval(s):
    m = re.match(r'([0-9.eE+-]+)fF$', s)
    return float(m.group(1))

cout, ctot_in, ctot_out = [], 0.0, 0.0
for a, b, v in caps:
    val = fval(v)
    ctot_in += val
    if val <= 0:
        continue
    wa, wb = weights(a), weights(b)
    parts = [(pa, pb, val * x * y) for pa, x in wa for pb, y in wb]
    keep = [p for p in parts if p[2] >= 0.02 * val] or [max(parts, key=lambda p: p[2])]
    k = val / sum(p[2] for p in keep)
    for pa, pb, pv in keep:
        cout.append((pa, pb, pv * k))
        ctot_out += pv * k

# ---- names --------------------------------------------------------------
labels = defaultdict(list)
for ln in open(mpath):
    t = ln.split()
    if t and t[0] == 'rlabel':
        labels[t[7]].append(((int(t[2]) + int(t[4])) / 2, (int(t[3]) + int(t[5])) / 2))
parent = {}
def find(x):
    while parent.get(x, x) != x:
        x = parent[x]
    return x
for ln in open(epath):
    if ln.startswith('equiv'):
        a, b = re.findall(r'"([^"]*)"', ln)
        parent[find(a)] = find(b)
present = {m[k] for m in mdev for k in ('d', 'g', 's', 'b')} | {x for c in caps for x in c[:2]}
canon = {}                                   # equivalence root -> netlist name
for n in present:
    canon[find(n)] = n
rename, links = {}, []
def nearest(net, xy):
    return min((p for p, _ in pieces[net]),
               key=lambda p: (where[p][0] - xy[0]) ** 2 + (where[p][1] - xy[1]) ** 2)
for name, pts in labels.items():
    root = find(name)
    if root not in canon or name.endswith('!'):
        continue
    net = canon[root]
    if nb(net) in killed:
        piece = nearest(nb(net), pts[0])
        if name == net:
            if piece not in rename.values():
                rename[piece] = name
            else:
                links.append((name, piece))
        else:
            links.append((name, piece))
    elif name != net:
        links.append((name, net))
rn = lambda x: rename.get(x, x)
seen_links = set()
links = [(a, b) for a, b in links if not (a in seen_links or seen_links.add(a))]

# ---- write ----------------------------------------------------------------
with open(opath, 'w') as fo:
    fo.write(f'* R+C extraction of {cpath.replace("_flatC.spice", "")}: Magic extresist '
             f'resistor networks merged into the plain extraction (tools/rcmerge.py)\n')
    for h in head[1:]:
        fo.write(h + '\n')
    for m in mdev:
        fo.write(' '.join([m['name'], rn(m['d']), rn(m['g']), rn(m['s']), rn(m['b']), m['type']] + m['rest']) + '\n')
        for c in m['cont']:
            fo.write(c + '\n')
    for i, (a, b, r) in enumerate(res):
        fo.write(f'R{i} {rn(a)} {rn(b)} {r:g}\n')
    for i, (a, b) in enumerate(links):
        fo.write(f'RL{i} {a} {rn(b)} 1m\n')
    for i, (a, b, v) in enumerate(cout):
        fo.write(f'C{i} {rn(a)} {rn(b)} {v:.4f}fF\n')
print(f'{opath}: {len(mdev)} transistors, {len(killed)} split nets, {fixed_terms} terminals placed by position, '
      f'{len(res)} resistors, {len(rename)} names restored, {len(links)} label links, C total {ctot_in:.2f} -> {ctot_out:.2f} fF')
