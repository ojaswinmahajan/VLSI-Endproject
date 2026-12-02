# Project_VLSI: simulation package (Ojaswin Mahajan, 2026122002)

Every number in `RESULTS.md` comes from a testbench in `sim/`.

## Folders

| Folder | What is in it | PDF questions |
|---|---|---|
| `layout/` | All Magic cells. `*_tap.mag` = each gate inside a small wrapper with a well/substrate tap and port labels (use these to extract a single gate). `cla4` = the CLA with taps, labels and its input nets wired. `cgate`, `base8`, `simd8` = Part II. | Q5, Q7, Q8, Part II Q1–Q2 |
| `sim/models/` | `TSMC_180nm.txt` (original) and `magic_models.lib` (same models renamed `nfet`/`pfet`, the names Magic writes). | |
| `sim/cells/<gate>/` | `<gate>_pre.sp`, `<gate>_post.spice`, `tb_<gate>.cir`, `plots/` | Q3 (pre), Q5 (post) |
| `sim/dff/` | `dff_pre.sp`, `dff_post.spice`, `tb_dff_tcq.cir`, `tb_dff_setup.cir`, `tb_dff_hold.cir`, `plots/` | Q4, Q5 |
| `sim/cla/` | `cla4_pre.sp`, `cla4_post.spice`, `tb_cla.cir` (worst-case delay) | Q3, Q9 |
| `sim/top/` | Full registered adder `cla_dff`: `tb_top_function.cir`, `tb_top_tpd.cir`, `tb_top_fmax.cir` + `tb_top_fmax_fail.cir`, `tb_top_power.cir` | Q6, Q8–Q11 |
| `sim/simd/` | `cgate_*`, `base8_*`, `simd8_*` netlists; `tb_cgate.cir`, `tb_delay_mode0.cir`, `tb_delay_mode1.cir`, `tb_power.cir` | Part II Q2–Q4 |
| `sim/floorplan/` | Floor-plan pictures drawn from the layout geometry | Q7 |
| `sim_rc/` | Post-layout netlists **with wire resistance** (R+C) for every block above, in the same sub-folders, with `tb_*_rc.cir` testbenches and `plots/`. See the R+C section below. | Q5, Q8–Q11, Part II (R+C check) |

## Running a simulation

```
cd sim/cells/nand
ngspice tb_nand.cir
```

Every testbench starts with two `.include` lines, one for the pre-layout and one for the post-layout netlist. Exactly one is active. To switch, move the `*` from one line to the other. Paths are relative, so run ngspice from the testbench's own folder. Each testbench prints its measurements (`tplh`, `tphl`, `tpd`, `tcq`, `tpd_max`, `pavg`, `pdp`, `edp`, `nerr` …) and opens one plot titled `Ojaswin-Mahajan-2026122002-Q#-…`. ngspice shows titles in lower case.

`tb_dff_setup.cir` and `tb_dff_hold.cir` print a sweep table (offset vs t_clk→Q). `tb_top_function.cir` and `tb_top_fmax*.cir` print `nerr`, the number of wrong output bits (0 means the adder works at that clock).

The warning `Pd = 0 is less than W` on post-layout runs is harmless. Magic assigns a shared diffusion's area to just one of the transistors sharing it.

## How the pre- and post-layout netlists map

The two netlists of each block have the **same transistor lines** (same names `M1000…`, same nodes, same W/L in λ with `.option scale=0.09u`). Pre-layout differs in only two ways:

- junction areas are estimated as AD = AS = 5·W, PD = PS = 2·W + 10 (your original schematic's formula), instead of the extracted values;
- there are no wiring capacitances (the `C…` lines).

Internal node names are Magic's. `a_16_11#` is the unlabelled node whose lower-left corner is at (16, 11)λ. `u/a_16_11#` means that node inside instance `u`, and `xor_6t_1/a_bar` means node `a_bar` inside instance `xor_6t_1`. Port names (a0…, s0…, clk, simd, Vdd, Gnd) come from the layout labels.

## Extracting live (e.g. in front of the instructor)

From the `layout/` folder (with your `SCN6M_DEEP.09.tech27` there):

```
magic -T SCN6M_DEEP.09.tech27 nand_tap
```

In the Magic console:

```
extract all
ext2spice hierarchy off
ext2spice cthresh 0
ext2spice -o ../sim/cells/nand/nand_post.spice
```

Then run `ngspice tb_nand.cir` with the post-layout `.include` line active. The extracted file is used **exactly as Magic writes it**: no renaming, because `magic_models.lib` already defines `nfet`/`pfet`.

| Block | Cell to load in Magic | Output file |
|---|---|---|
| a gate | `<gate>_tap` | `../sim/cells/<gate>/<gate>_post.spice` |
| D flip-flop | `dff` | `../sim/dff/dff_post.spice` |
| CLA | `cla4` | `../sim/cla/cla4_post.spice` |
| full registered adder | `cla_dff` | `../sim/top/cla_dff_post.spice` |
| gating cell / 8-bit adders | `cgate` / `base8` / `simd8` | `../sim/simd/<cell>_post.spice` |

## R+C post-layout (`sim_rc/`)

The netlists in `sim/` contain every parasitic capacitance (to ground and between wires) but no wire resistance. `sim_rc/` repeats all post-layout simulations with the resistance of polysilicon, diffusion, metal and contacts added as resistor networks (≈950 resistors in the full adder). Results are in `RESULTS.md`, section "R+C post-layout". Delays change by less than 1 %.

Run them exactly like the others, e.g. `cd sim_rc/cla` then `ngspice tb_cla_rc.cir`. Each folder has its own netlist `<cell>_postRC.spice`, and `sim_rc/models/` is a copy of `sim/models/`.

**Why not Magic's own R+C command.** Magic 8.3 can write R+C netlists directly (`ext2spice extresist on`), but on these layouts that netlist is wrong: for `cla4` it drops 25 of the 104 transistors and sets the drain/source areas of the remaining ones to zero. So Magic is used for both real extraction steps, and a short script (`sim_rc/tools/rcmerge.py`) does the final merge:

1. Magic extracts the flattened cell normally: all transistors, junction areas and capacitances (`<cell>_flatC.spice`).
2. Magic's `extresist` computes the resistor network of every net (`<cell>_flat.res.ext`).
3. `rcmerge.py` replaces each net in (1) by its network from (2), connects every transistor terminal to the piece of wire it really touches, and shares the net's capacitance over the pieces in the proportions Magic computed (totals are unchanged). It checks that no transistor is lost and that each net stays connected.

**Extracting live.** From the `layout/` folder, start `magic -T SCN6M_DEEP.09.tech27`, then in the Magic console:

```
set cell cla_dff
source ../sim_rc/tools/extract_rc.tcl
```

and in a terminal in the same folder:

```
python3 ../sim_rc/tools/rcmerge.py cla_dff_flatC.spice cla_dff_flat.res.ext cla_dff_flat.mag cla_dff_flat.ext cla_dff_postRC.spice
```

Use `cell` = `<gate>_tap`, `dff`, `cla4`, `cla_dff`, `cgate`, `base8` or `simd8`. Use a variable name other than `c` in the Magic console: with a Tcl variable called `c` set, Magic 8.3's `ext2spice` merges every net whose name ends in `/c` into one node.

**Node names.** Ports and labelled nodes keep their names (`a0`, `s0`, `clk`, `dff_4/d`, …), so the testbenches are the same as in `sim/`. A wire split into a network becomes pieces `<net>.t0, .t1 …` (at transistor terminals) and `<net>.n0 …` (inside the wire). Because the cell is flattened first, unlabelled internal nodes are named from top-level coordinates (`a_119_190#`) instead of instance paths.

**Limits.** The supply rails stay ideal (Magic does not split the global `Vdd!`/`Gnd!` nets). A net driven only by a testbench source (for example `in1` of a gate tested alone) gets no network, because Magic needs a driving transistor. In `cla_dff`, where flip-flops drive the CLA inputs, all those nets are included. Magic 8.3's `extresist` is not exactly repeatable: a second extraction of `cla4` can give a different number of resistors (430–560 seen), but the CLA delay stays within 0.1 % (668.7–669.3 ps).

## What changed in the layouts this session

- **`cla4.mag` (new):** your `cla_new` plus taps, port labels and the internal wiring of the nine input nets (each a_i/b_i/c0 now reaches both of its pins inside the cell). Your `cla_new.mag` and `cla_dff.mag` are unchanged, because in `cla_dff` those nets are wired at the top level.
- **`*_tap.mag`, `cgate.mag`, `simd8.mag`, `base8.mag`:** new.
- All cells are DRC-clean. Every netlist was checked: transistor count, body ties, and connectivity against the schematic. The extracted `cla4` adds correctly for all 512 input combinations, and `base8`/`simd8` for 40 vectors in each mode.
