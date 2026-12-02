* NOR2 -- PRE-LAYOUT (schematic) netlist
* Same devices, node names, sizes and units as nor_post.spice (the extracted layout),
* so the two map line by line. Pre-layout = no wiring capacitance, and junction
* areas estimated for a single-contact diffusion: AD=AS=5*W, PD=PS=2*W+10 (lambda).
.option scale=0.09u
M1000 Gnd in2 out Gnd nfet w=4 l=2 ad=20 pd=18 as=20 ps=18
M1001 u/a_16_35# in1 Vdd Vdd pfet w=20 l=2 ad=100 pd=50 as=100 ps=50
M1002 out in2 u/a_16_35# Vdd pfet w=20 l=2 ad=100 pd=50 as=100 ps=50
M1003 out in1 Gnd Gnd nfet w=4 l=2 ad=20 pd=18 as=20 ps=18
