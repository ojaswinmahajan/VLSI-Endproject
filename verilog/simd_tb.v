`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Ojaswin Mahajan (2026122002) -- VLSI Design course project, Part III
// Testbench : simd_tb  (device under test: simd8bitTop = registered simd8bit)
// Clock 100 MHz. Each vector (a, b, cin, simd) is applied at a rising edge and
// checked 1 ns after the second following edge. sum, cout and cout_lo are all
// compared with an independent reference model:
//   simd=0 : {cout, sum} = a + b + cin                (cout_lo = carry of a[3:0]+b[3:0]+cin)
//   simd=1 : {cout_lo, sum[3:0]} = a[3:0] + b[3:0] + cin
//            {cout,    sum[7:4]} = a[7:4] + b[7:4]   (no carry across the boundary)
//
// Phase 1 - directed vectors, each applied in mode 0 and then mode 1:
//   D1  FF+00+0      carry chain primed, no carry in
//   D2  FF+00+1      PDF worst case: cin ripples through all 8 bits (mode 0)
//                    mode 1: lower half wraps to 0, upper half stays F
//   D3  0F+01+0      carry generated exactly at the 4-bit boundary
//   D4  F0+10+0      carry out of the upper half only
//   D5  88+88+1      both halves generate a carry
//   D6  7F+01+0      boundary carry feeds an upper half that does not overflow
//   D7  A5+5A+1      all bits propagate, carry from cin
// Phase 2 - exhaustive: all 256 x 256 x 2 combinations of a, b, cin in each mode
//           (262144 vectors).
//////////////////////////////////////////////////////////////////////////////////
module simd_tb;
    reg        clk, reset, cin, simd;
    reg  [7:0] a, b;
    wire [7:0] sum;
    wire       cout, cout_lo;
    reg  [8*28:1] phase;     // test now applied to the inputs (ASCII in the waveform viewer)
    reg  [8*28:1] checked;   // test whose result is now on the outputs, with ok / FAIL
    integer errors, total;

    simd8bitTop dut(.a(a), .b(b), .cin(cin), .clk(clk), .reset(reset),
                    .simd(simd), .sum(sum), .cout(cout), .cout_lo(cout_lo));

    initial clk = 0;
    always #5 clk = ~clk;

    reg [4:0] lo, hi;
    reg [8:0] full;
    reg [7:0] exp_sum;
    reg       exp_cout, exp_cout_lo;

    task check_vec(input [8*28:1] name, input [7:0] av, input [7:0] bv, input cv, input mv);
        begin
            // reference model
            lo   = av[3:0] + bv[3:0] + cv;
            full = av + bv + cv;
            hi   = av[7:4] + bv[7:4];
            exp_cout_lo = lo[4];
            if (mv == 1'b0) begin exp_sum = full[7:0];          exp_cout = full[8]; end
            else            begin exp_sum = {hi[3:0], lo[3:0]}; exp_cout = hi[4];   end

            @(posedge clk) begin a <= av; b <= bv; cin <= cv; simd <= mv; phase <= name; end
            @(posedge clk);                      // input flip-flops capture
            @(posedge clk);                      // output flip-flops capture
            #1;
            total = total + 1;
            checked = (sum === exp_sum && cout === exp_cout && cout_lo === exp_cout_lo) ? {name, " ok"} : {name, " FAIL"};
            if (sum !== exp_sum || cout !== exp_cout || cout_lo !== exp_cout_lo) begin
                errors = errors + 1;
                $display("FAIL simd=%b a=%h b=%h cin=%b: got sum=%h cout=%b cout_lo=%b, expected sum=%h cout=%b cout_lo=%b",
                         mv, av, bv, cv, sum, cout, cout_lo, exp_sum, exp_cout, exp_cout_lo);
            end
        end
    endtask

    task directed(input [8*28:1] name, input [7:0] av, input [7:0] bv, input cv, input mv);
        begin
            check_vec(name, av, bv, cv, mv);
            $display("%0s mode%0d : a=%h b=%h cin=%b -> cout=%b sum=%h cout_lo=%b",
                     name, mv, av, bv, cv, cout, sum, cout_lo);
        end
    endtask

    integer m, i, j, c;
    initial begin
`ifdef DUMP
        $dumpfile("simd_tb.vcd"); $dumpvars(0, simd_tb);
`endif
        errors = 0; total = 0;
        a = 0; b = 0; cin = 0; simd = 0; reset = 1; phase = "reset"; checked = "";
        repeat (2) @(posedge clk);
        #1 reset = 0;

        for (m = 0; m < 2; m = m + 1) begin
            directed("D1 FF+00, cin=0",      8'hFF, 8'h00, 1'b0, m[0]);
            directed("D2 FF+00, cin=1 worst",8'hFF, 8'h00, 1'b1, m[0]);
            directed("D3 0F+01 boundary",    8'h0F, 8'h01, 1'b0, m[0]);
            directed("D4 F0+10 upper carry", 8'hF0, 8'h10, 1'b0, m[0]);
            directed("D5 88+88+1",           8'h88, 8'h88, 1'b1, m[0]);
            directed("D6 7F+01",             8'h7F, 8'h01, 1'b0, m[0]);
            directed("D7 A5+5A+1",           8'hA5, 8'h5A, 1'b1, m[0]);
        end
`ifdef DUMP
        $dumpoff;
`endif
        for (m = 0; m < 2; m = m + 1) begin
            for (c = 0; c < 2; c = c + 1)
                for (i = 0; i < 256; i = i + 1)
                    for (j = 0; j < 256; j = j + 1)
                        check_vec(m ? "exhaustive mode 1" : "exhaustive mode 0", i[7:0], j[7:0], c[0], m[0]);
        end

        if (errors == 0) $display("PASS: %0d vectors (14 directed + 262144 exhaustive), both modes, 0 mismatches", total);
        else             $display("DONE: %0d mismatches out of %0d vectors", errors, total);
        $finish;
    end
endmodule
