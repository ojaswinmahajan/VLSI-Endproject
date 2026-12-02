* 6T XNOR  y = !(a ^ b) -- PRE-LAYOUT (schematic) netlist
* Same devices, node names, sizes and units as xnor_6t_post.spice (the extracted layout),
* so the two map line by line. Pre-layout = no wiring capacitance, and junction
* areas estimated for a single-contact diffusion: AD=AS=5*W, PD=PS=2*W+10 (lambda).
.option scale=0.09u
M1000 b a y Gnd nfet w=6 l=2 ad=30 pd=22 as=30 ps=22
M1001 y b a Gnd nfet w=6 l=2 ad=30 pd=22 as=30 ps=22
M1002 a_bar a Gnd Gnd nfet w=4 l=2 ad=20 pd=18 as=20 ps=18
M1003 b a_bar y Vdd pfet w=15 l=2 ad=75 pd=40 as=75 ps=40
M1004 y b a_bar Vdd pfet w=15 l=2 ad=75 pd=40 as=75 ps=40
M1005 a_bar a Vdd Vdd pfet w=10 l=2 ad=50 pd=30 as=50 ps=30
