`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Ojaswin Mahajan (2026122002) -- VLSI Design course project, Part III
// Module : simd8bitTop
// Registered SIMD adder: input flip-flops (a, b, cin, simd) -> simd8bit ->
// output flip-flops (sum, cout, cout_lo). SIMD_MODE is registered with the
// data so a mode change takes effect on the same edge as new operands.
// Latency: 2 clock edges. reset is synchronous, active high.
//////////////////////////////////////////////////////////////////////////////////
module simd8bitTop(
    input  [7:0] a, b,
    input        cin, clk, reset, simd,
    output reg [7:0] sum,
    output reg       cout,
    output reg       cout_lo
);
    reg  [7:0] abus, bbus;    // input flip-flops
    reg        cinwire, simdreg;
    wire [7:0] sumbus;
    wire       coutwire, coutlowire;

    simd8bit sla(.a(abus), .b(bbus), .cin(cinwire), .simd(simdreg),
                 .sum(sumbus), .cout(coutwire), .cout_lo(coutlowire));

    always @(posedge clk) begin
        if (reset) begin
            abus <= 8'h00;  bbus <= 8'h00;  cinwire <= 1'b0;  simdreg <= 1'b0;
            sum  <= 8'h00;  cout <= 1'b0;   cout_lo <= 1'b0;
        end else begin
            abus <= a;      bbus <= b;      cinwire <= cin;   simdreg <= simd;
            sum  <= sumbus; cout <= coutwire; cout_lo <= coutlowire;
        end
    end
endmodule
