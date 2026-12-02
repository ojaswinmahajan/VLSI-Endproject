`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Ojaswin Mahajan (2026122002) -- VLSI Design course project, Part III
// Module : simd_top  (Boolean board top for the registered SIMD adder, simd8bitTop)
//
//   sw[7:0] = A        sw[15:8] = B
//   btn[0]  = press to toggle Cin (0 -> 1 -> 0 ...)
//   btn[1]  = hold: Cin keeps toggling, 10 us high / 10 us low (50 kHz)
//   btn[2]  = press to toggle SIMD_MODE (0 = one 8-bit add, 1 = two 4-bit adds)
//   led[7:0] = sum, led[8] = cout, led[9] = cout_lo (carry of the lower 4 bits),
//   led[14] = SIMD_MODE, led[15] = Cin
//   Oscilloscope: Cin  -> Pmod JA1_P, JA1_N, JA2_P, JA2_N (and the same JB pins), servo0
//                 cout -> Pmod JA3_P, JA3_N, JA4_P, JA4_N (and the same JB pins), servo1
//
// The adder is clocked at 1 MHz, so cout changes 2 us after Cin.
// With A = FF, B = 00: SIMD_MODE = 0 -> cout follows Cin (carry crosses all 8 bits);
//                      SIMD_MODE = 1 -> cout stays 0 (the carry is blocked at bit 4).
//////////////////////////////////////////////////////////////////////////////////
module simd_top (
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

    // Cin and SIMD_MODE from the buttons
    wire p0, hold1, p2;
    debounce db0 (.clk(clk_1mhz), .btn(btn[0]), .level(),      .press(p0));
    debounce db1 (.clk(clk_1mhz), .btn(btn[1]), .level(hold1), .press());
    debounce db2 (.clk(clk_1mhz), .btn(btn[2]), .level(),      .press(p2));

    reg cin_btn = 1'b0, simd = 1'b0;
    always @(posedge clk_1mhz) begin
        if (p0) cin_btn <= ~cin_btn;
        if (p2) simd    <= ~simd;
    end

    reg [3:0] wcnt = 4'd0;
    reg       wave = 1'b0;                        // 50 kHz square wave
    always @(posedge clk_1mhz) begin
        if (wcnt == 4'd9) begin wcnt <= 4'd0; wave <= ~wave; end
        else wcnt <= wcnt + 4'd1;
    end

    wire cin = hold1 ? wave : cin_btn;

    // the adder
    wire [7:0] sum;
    wire       cout, cout_lo;
    simd8bitTop dut (.a(sw[7:0]), .b(sw[15:8]), .cin(cin), .clk(clk_1mhz), .reset(por[3]),
                     .simd(simd), .sum(sum), .cout(cout), .cout_lo(cout_lo));

    assign led    = {cin, simd, 4'b0, cout_lo, cout, sum};
    assign ja     = {cout, cout, cout, cout, cin, cin, cin, cin};
    assign jb     = ja;
    assign servo0 = cin;
    assign servo1 = cout;
endmodule
