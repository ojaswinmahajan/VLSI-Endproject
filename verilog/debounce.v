`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Ojaswin Mahajan (2026122002) -- VLSI Design course project, Part III
// Module : debounce  (used by cla_top and simd_top)
// level = button state after a 2-flop synchroniser and a 16 ms debounce
//         (2^14 cycles of the 1 MHz clock); press = one-cycle pulse per press.
//////////////////////////////////////////////////////////////////////////////////
module debounce (
    input      clk,
    input      btn,
    output reg level = 1'b0,
    output     press
);
    reg [1:0]  s = 2'b00;
    reg [13:0] cnt = 14'd0;
    reg        level_d = 1'b0;
    always @(posedge clk) begin
        s       <= {s[0], btn};
        level_d <= level;
        if (s[1] == level) cnt <= 14'd0;
        else begin
            cnt <= cnt + 14'd1;
            if (&cnt) level <= s[1];
        end
    end
    assign press = level & ~level_d;
endmodule
