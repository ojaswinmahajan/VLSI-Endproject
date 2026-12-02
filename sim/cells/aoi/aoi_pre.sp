* AOI21  y = !(a.b + c) -- PRE-LAYOUT (schematic) netlist
* Same devices, node names, sizes and units as aoi_post.spice (the extracted layout),
* so the two map line by line. Pre-layout = no wiring capacitance, and junction
* areas estimated for a single-contact diffusion: AD=AS=5*W, PD=PS=2*W+10 (lambda).
.option scale=0.09u
M1000 u/a_20_37# b Vdd Vdd pfet w=20 l=2 ad=100 pd=50 as=100 ps=50
M1001 y c Gnd Gnd nfet w=8 l=2 ad=40 pd=26 as=40 ps=26
M1002 u/a_20_37# c y Vdd pfet w=20 l=2 ad=100 pd=50 as=100 ps=50
M1003 u/a_34_14# a y Gnd nfet w=8 l=2 ad=40 pd=26 as=40 ps=26
M1004 Gnd b u/a_34_14# Gnd nfet w=8 l=2 ad=40 pd=26 as=40 ps=26
M1005 Vdd a u/a_20_37# Vdd pfet w=20 l=2 ad=100 pd=50 as=100 ps=50
