`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Ojaswin Mahajan (2026122002) -- VLSI Design course project, Part III
// Module : clatop
// Registered 4-bit CLA, the same arrangement as the Part I layout (cla_dff):
// input flip-flops (a, b, cin) -> cla4bit -> output flip-flops (sum, cout).
// Latency: a result appears 2 clock edges after its inputs are applied.
// reset is synchronous and active high; it clears all flip-flops.
//////////////////////////////////////////////////////////////////////////////////
module clatop(
    input  [3:0] a, b,
    input        clk, reset, cin,
    output reg [3:0] sum,
    output reg       cout
);
    reg  [3:0] abus, bbus;    // input flip-flops
    reg        cinwire;
    wire [3:0] sumbus;        // CLA outputs (combinational)
    wire       coutwire;

    cla4bit cla0(.a(abus), .b(bbus), .cin(cinwire), .sum(sumbus), .cout(coutwire));

    always @(posedge clk) begin
        if (reset) begin
            abus <= 4'b0000;  bbus <= 4'b0000;  cinwire <= 1'b0;
            sum  <= 4'b0000;  cout <= 1'b0;
        end else begin
            abus <= a;        bbus <= b;        cinwire <= cin;
            sum  <= sumbus;   cout <= coutwire;
        end
    end
endmodule
