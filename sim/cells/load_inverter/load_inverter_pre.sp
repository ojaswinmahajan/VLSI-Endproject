* Load inverter (Wn/Wp = 10/20 lambda) -- PRE-LAYOUT (schematic) netlist
* Same devices, node names, sizes and units as load_inverter_post.spice (the extracted layout),
* so the two map line by line. Pre-layout = no wiring capacitance, and junction
* areas estimated for a single-contact diffusion: AD=AS=5*W, PD=PS=2*W+10 (lambda).
.option scale=0.09u
M1000 out in1 Vdd Vdd pfet w=20 l=2 ad=100 pd=50 as=100 ps=50
M1001 out in1 Gnd Gnd nfet w=10 l=2 ad=50 pd=30 as=50 ps=30
