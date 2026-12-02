`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Ojaswin Mahajan (2026122002) -- VLSI Design course project, Part III
// Testbench : cla_tb  (device under test: clatop = registered cla4bit)
// Clock 100 MHz (10 ns). Each vector is applied at a rising edge and checked
// 1 ns after the second following edge (input flops, then output flops).
//
// Phase 1 - directed vectors (each names the CLA behaviour it exercises):
//   T1  0+0+0      = 0x00   nothing generated or propagated
//   T2  F+0+0      = 0x0F   all 4 bits propagate, no carry in
//   T3  F+0+1      = 0x10   PDF worst case: cin ripples through all 4 propagates
//   T4  E+0+1      = 0x0F   true worst case of the layout (launch from a0) ...
//   T5  F+0+1      = 0x10   ... a0 0->1 turns p0 on, carry runs to cout
//   T6  F+F+1      = 0x1F   all bits generate
//   T7  5+A+0      = 0x0F   alternating propagate, no carry
//   T8  5+A+1      = 0x10   alternating propagate with carry in
//   T9  8+8+0      = 0x10   generate only in bit 3
//   T10 7+1+0      = 0x08   carry generated in bit 0, propagated to bit 3
// Phase 2 - exhaustive: all 16 x 16 x 2 = 512 combinations of a, b, cin.
// The testbench prints PASS and the number of vectors, or each mismatch.
//////////////////////////////////////////////////////////////////////////////////
module cla_tb;
    reg        clk, reset, cin;
    reg  [3:0] a, b;
    wire       cout;
    wire [3:0] sum;
    reg  [8*28:1] phase;     // test now applied to a, b, cin (ASCII in the waveform viewer)
    reg  [8*28:1] checked;   // test whose result is now on sum, cout, with ok / FAIL
    integer errors, total;

    clatop dut(.a(a), .b(b), .clk(clk), .reset(reset), .cin(cin), .sum(sum), .cout(cout));

    initial clk = 0;
    always #5 clk = ~clk;

    task check(input [8*28:1] name, input [3:0] av, input [3:0] bv, input cv);
        reg [4:0] expv;
        begin
            expv = av + bv + cv;                 // reference model
            @(posedge clk) begin a <= av; b <= bv; cin <= cv; phase <= name; end
            @(posedge clk);                      // input flip-flops capture
            @(posedge clk);                      // output flip-flops capture
            #1;
            total = total + 1;
            checked = ({cout, sum} === expv) ? {name, " ok"} : {name, " FAIL"};
            if ({cout, sum} !== expv) begin
                errors = errors + 1;
                $display("FAIL  a=%h b=%h cin=%b : got cout=%b sum=%h, expected cout=%b sum=%h",
                         av, bv, cv, cout, sum, expv[4], expv[3:0]);
            end
        end
    endtask

    task directed(input [8*28:1] name, input [3:0] av, input [3:0] bv, input cv);
        begin
            check(name, av, bv, cv);
            $display("%0s : a=%h b=%h cin=%b -> cout=%b sum=%h", name, av, bv, cv, cout, sum);
        end
    endtask

    integer i, j, c;
    initial begin
`ifdef DUMP
        $dumpfile("cla_tb.vcd"); $dumpvars(0, cla_tb);
`endif
        errors = 0; total = 0;
        a = 0; b = 0; cin = 0; reset = 1; phase = "reset"; checked = "";
        repeat (2) @(posedge clk);
        #1 reset = 0;

        directed("T1 zero",               4'h0, 4'h0, 1'b0);
        directed("T2 propagate, cin=0",   4'hF, 4'h0, 1'b0);
        directed("T3 PDF worst, cin=1",   4'hF, 4'h0, 1'b1);
        directed("T4 a=E, cin=1",         4'hE, 4'h0, 1'b1);
        directed("T5 worst a0 launch",    4'hF, 4'h0, 1'b1);
        directed("T6 all generate",       4'hF, 4'hF, 1'b1);
        directed("T7 5+A, cin=0",         4'h5, 4'hA, 1'b0);
        directed("T8 5+A, cin=1",         4'h5, 4'hA, 1'b1);
        directed("T9 generate bit3",      4'h8, 4'h8, 1'b0);
        directed("T10 carry bit0->3",     4'h7, 4'h1, 1'b0);
`ifdef DUMP
        $dumpoff;
`endif
        for (c = 0; c < 2; c = c + 1)
            for (i = 0; i < 16; i = i + 1)
                for (j = 0; j < 16; j = j + 1)
                    check("exhaustive", i[3:0], j[3:0], c[0]);

        if (errors == 0) $display("PASS: %0d vectors (10 directed + 512 exhaustive), 0 mismatches", total);
        else             $display("DONE: %0d mismatches out of %0d vectors", errors, total);
        $finish;
    end
endmodule
