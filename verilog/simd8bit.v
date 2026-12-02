`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Ojaswin Mahajan (2026122002) -- VLSI Design course project, Part III
// Module : simd8bit
// SIMD-reconfigurable 8-bit adder built from two 4-bit CLAs (CLA0, CLA1).
//   simd = 0 : 8-bit mode.      CLA0 carry-out feeds CLA1 carry-in.
//   simd = 1 : dual 4-bit mode. The carry into CLA1 is forced to 0, so
//              {sum[7:4], cout} = a[7:4] + b[7:4] and
//              {cout_lo, sum[3:0]} = a[3:0] + b[3:0] + cin are independent.
// The carry-gating cell is  cin_hi = c4 & ~simd  (transmission gate plus
// pull-down in the layout, an AND with inverted SIMD_MODE here).
// cout_lo is CLA0's own carry-out (before gating), the carry of the lower
// 4-bit result in dual mode.
//////////////////////////////////////////////////////////////////////////////////
module simd8bit(
    input  [7:0] a, b,
    input        cin, simd,
    output [7:0] sum,
    output       cout,       // carry-out of CLA1 (8-bit carry / upper 4-bit carry)
    output       cout_lo     // carry-out of CLA0
);
    wire c4;                 // CLA0 carry-out
    wire cin_hi;             // CLA1 carry-in after the gating cell

    assign cin_hi  = c4 & ~simd;      // carry-gating cell
    assign cout_lo = c4;

    cla4bit cla0(.a(a[3:0]), .b(b[3:0]), .cin(cin),    .sum(sum[3:0]), .cout(c4));
    cla4bit cla1(.a(a[7:4]), .b(b[7:4]), .cin(cin_hi), .sum(sum[7:4]), .cout(cout));
endmodule
