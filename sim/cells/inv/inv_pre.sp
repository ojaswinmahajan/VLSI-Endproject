* Inverter (Wn/Wp = 4/10 lambda) -- PRE-LAYOUT (schematic) netlist
* Same devices, node names, sizes and units as inv_post.spice (the extracted layout),
* so the two map line by line. Pre-layout = no wiring capacitance, and junction
* areas estimated for a single-contact diffusion: AD=AS=5*W, PD=PS=2*W+10 (lambda).
.option scale=0.09u
M1000 out in1 Gnd Gnd nfet w=4 l=2 ad=20 pd=18 as=20 ps=18
M1001 out in1 Vdd Vdd pfet w=10 l=2 ad=50 pd=30 as=50 ps=30
