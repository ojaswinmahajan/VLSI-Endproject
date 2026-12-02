* Carry-gating cell (cgate) -- PRE-LAYOUT (schematic) netlist
* Same devices, node names, sizes and units as cgate_post.spice (extracted layout),
* so the two map line by line ('xor_6t_1/a_bar' = node a_bar inside instance xor_6t_1, etc.).
* Pre-layout = no wiring capacitance; junctions AD=AS=5*W, PD=PS=2*W+10 (lambda).
.option scale=0.09u
M1000 uinv/out simd Gnd Gnd nfet w=4 l=2 ad=20 pd=18 as=20 ps=18
M1001 uinv/out simd Vdd Vdd pfet w=10 l=2 ad=50 pd=30 as=50 ps=30
M1002 Gnd simd y Gnd nfet w=8 l=2 ad=40 pd=26 as=40 ps=26
M1003 y uinv/out a Gnd nfet w=8 l=2 ad=40 pd=26 as=40 ps=26
M1004 y simd a Vdd pfet w=15 l=2 ad=75 pd=40 as=75 ps=40
