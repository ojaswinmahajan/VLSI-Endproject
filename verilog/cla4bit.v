`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Ojaswin Mahajan (2026122002) -- VLSI Design course project, Part III
// Module : cla4bit
// 4-bit carry-lookahead adder, behavioural description.
//
// The equations follow the same Sklansky prefix tree as the transistor-level
// design of Part I, so every internal signal here has a node in the layout:
//   bit level : p_i = a_i ^ b_i (propagate)      g_i = a_i & b_i (generate)
//   Cin merge : G0   = g0 | p0 & cin                       (carry into bit 1)
//   level 1   : G1:0 = g1 | p1 & G0
//               G3:2 = g3 | p3 & g2        P3:2 = p3 & p2
//   level 2   : G2:0 = g2 | p2 & G1:0                       (carry into bit 3)
//               G3:0 = G3:2 | P3:2 & G1:0                   (carry out)
//   sums      : s_i  = p_i ^ c_i, with c0 = cin, c1 = G0, c2 = G1:0, c3 = G2:0
// No carry ripples from bit to bit: c4 is two AND-OR levels after G0.
//////////////////////////////////////////////////////////////////////////////////
module cla4bit(
    input  [3:0] a, b,
    input        cin,
    output reg [3:0] sum,
    output reg       cout
);
    reg [3:0] p, g;          // bit propagate / generate
    reg [4:0] c;             // carries: c[0] = cin ... c[4] = cout
    reg       g32, p32;      // group generate / propagate of bits 3:2

    always @(*) begin
        p    = a ^ b;
        g    = a & b;
        c[0] = cin;
        c[1] = g[0] | (p[0] & cin);              // G0
        c[2] = g[1] | (p[1] & c[1]);             // G1:0
        c[3] = g[2] | (p[2] & c[2]);             // G2:0
        g32  = g[3] | (p[3] & g[2]);             // G3:2
        p32  = p[3] & p[2];                      // P3:2
        c[4] = g32 | (p32 & c[2]);               // G3:0
        sum  = p ^ c[3:0];
        cout = c[4];
    end
endmodule
