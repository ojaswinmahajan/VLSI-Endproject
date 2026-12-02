`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Ojaswin Mahajan (2026122002) -- VLSI Design course project, Part III
// Module : cla_top  (Boolean board top for the registered 4-bit CLA, clatop)
//
//   sw[3:0] = A        sw[7:4] = B
//   btn[0]  = press to toggle Cin (0 -> 1 -> 0 ...)
//   btn[1]  = hold: Cin keeps toggling, 10 us high / 10 us low (50 kHz)
//   btn[2]  = not used (kept so both tops share one constraints file)
//   led[3:0] = sum, led[4] = cout, led[15] = Cin
//   Oscilloscope: Cin  -> Pmod JA1_P, JA1_N, JA2_P, JA2_N (and the same JB pins), servo0
//                 cout -> Pmod JA3_P, JA3_N, JA4_P, JA4_N (and the same JB pins), servo1
//
// The adder is clocked at 1 MHz (100 MHz / 100), so cout changes 2 clock
// cycles = 2 us after Cin: one cycle in the input flip-flops, one in the
// output flip-flops.
//////////////////////////////////////////////////////////////////////////////////
module cla_top (
    input         clk,                // 100 MHz oscillator
    input  [15:0] sw,
    input  [2:0]  btn,
    output [15:0] led,
    output [7:0]  ja, jb,             // Pmod A and B
    output        servo0, servo1      // servo headers (backup probe points)
);
    // 1 MHz clock for the adder
    reg [5:0] div = 6'd0;
    reg       clk_1mhz_q = 1'b0;
    always @(posedge clk) begin
        if (div == 6'd49) begin div <= 6'd0; clk_1mhz_q <= ~clk_1mhz_q; end
        else div <= div + 6'd1;
    end
    wire clk_1mhz;
    BUFG bufg_1mhz (.I(clk_1mhz_q), .O(clk_1mhz));

    reg [3:0] por = 4'hF;                         // power-on reset
    always @(posedge clk_1mhz) por <= {por[2:0], 1'b0};

    // Cin from the buttons
    wire p0, hold1;
    debounce db0 (.clk(clk_1mhz), .btn(btn[0]), .level(),      .press(p0));
    debounce db1 (.clk(clk_1mhz), .btn(btn[1]), .level(hold1), .press());

    reg cin_btn = 1'b0;
    always @(posedge clk_1mhz) if (p0) cin_btn <= ~cin_btn;

    reg [3:0] wcnt = 4'd0;
    reg       wave = 1'b0;                        // 50 kHz square wave
    always @(posedge clk_1mhz) begin
        if (wcnt == 4'd9) begin wcnt <= 4'd0; wave <= ~wave; end
        else wcnt <= wcnt + 4'd1;
    end

    wire cin = hold1 ? wave : cin_btn;

    // the adder
    wire [3:0] sum;
    wire       cout;
    clatop dut (.a(sw[3:0]), .b(sw[7:4]), .clk(clk_1mhz), .reset(por[3]), .cin(cin),
                .sum(sum), .cout(cout));

    assign led    = {cin, 10'b0, cout, sum};
    assign ja     = {cout, cout, cout, cout, cin, cin, cin, cin};
    assign jb     = ja;
    assign servo0 = cin;
    assign servo1 = cout;
endmodule
