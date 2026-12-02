* NAND2 -- PRE-LAYOUT (schematic) netlist
* Same devices, node names, sizes and units as nand_post.spice (the extracted layout),
* so the two map line by line. Pre-layout = no wiring capacitance, and junction
* areas estimated for a single-contact diffusion: AD=AS=5*W, PD=PS=2*W+10 (lambda).
.option scale=0.09u
M1000 Vdd in2 out Vdd pfet w=10 l=2 ad=50 pd=30 as=50 ps=30
M1001 u/a_16_11# in1 Gnd Gnd nfet w=8 l=2 ad=40 pd=26 as=40 ps=26
M1002 out in1 Vdd Vdd pfet w=10 l=2 ad=50 pd=30 as=50 ps=30
M1003 out in2 u/a_16_11# Gnd nfet w=8 l=2 ad=40 pd=26 as=40 ps=26
