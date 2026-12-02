# R+C extraction of one cell (Magic 8.3).  Run from the layout/ folder:
#   magic -T SCN6M_DEEP.09.tech27
#   % set cell cla_dff
#   % source ../sim_rc/tools/extract_rc.tcl
# then, in a terminal in the same folder:
#   python3 ../sim_rc/tools/rcmerge.py ${cell}_flatC.spice ${cell}_flat.res.ext ${cell}_flat.mag ${cell}_flat.ext ${cell}_postRC.spice
# (for a single gate use cell = <gate>_tap, e.g. nand_tap)

load $cell
flatten ${cell}_flat
load ${cell}_flat
save ${cell}_flat
select top cell

# 1. plain extraction of the flattened cell: devices, junction areas, all C
extract all
ext2spice hierarchy off
ext2spice cthresh 0
ext2spice rthresh infinite
ext2spice -o ${cell}_flatC.spice

# 2. resistor networks of every net (writes ${cell}_flat.res.ext)
ext2sim labels on
ext2sim cthresh 0
ext2sim rthresh 0
ext2sim
extresist all

# Not used on purpose: "ext2spice extresist on".  In Magic 8.3 it drops the
# transistors of split nets (25 of 104 in cla4) and zeroes their junction
# areas, so rcmerge.py does that final merge instead.
