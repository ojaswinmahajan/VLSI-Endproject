* TSPC D flip-flop (9T + output inverter) -- PRE-LAYOUT (schematic) netlist
* Same devices, node names, sizes and units as dff_post.spice (extracted layout).
* Node map: a_6_30# = stage-1 output, a_2_8# = stage-2 output, a_55_37# = stage-3 output,
* a_22_37#, a_9_8#, a_62_8# = stack-internal nodes.  AD=AS=5*W, PD=PS=2*W+10 (lambda).
.option scale=0.09u
M1000 a_9_8# a_6_30# a_2_8# Gnd nfet w=4 l=2 ad=20 pd=18 as=20 ps=18
M1001 out a_55_37# Vdd Vdd pfet w=20 l=2 ad=100 pd=50 as=100 ps=50
M1002 Gnd clk a_9_8# Gnd nfet w=4 l=2 ad=20 pd=18 as=20 ps=18
M1003 a_2_8# clk Vdd Vdd pfet w=10 l=2 ad=50 pd=30 as=50 ps=30
M1004 a_6_30# d Gnd Gnd nfet w=4 l=2 ad=20 pd=18 as=20 ps=18
M1005 a_55_37# clk a_62_8# Gnd nfet w=4 l=2 ad=20 pd=18 as=20 ps=18
M1006 Vdd d a_22_37# Vdd pfet w=10 l=2 ad=50 pd=30 as=50 ps=30
M1007 out a_55_37# Gnd Gnd nfet w=10 l=2 ad=50 pd=30 as=50 ps=30
M1008 Vdd a_2_8# a_55_37# Vdd pfet w=10 l=2 ad=50 pd=30 as=50 ps=30
M1009 a_22_37# clk a_6_30# Vdd pfet w=10 l=2 ad=50 pd=30 as=50 ps=30
M1010 a_62_8# a_2_8# Gnd Gnd nfet w=4 l=2 ad=20 pd=18 as=20 ps=18
