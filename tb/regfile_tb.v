`timescale 1ns/1ps

module regfile_tb;

    reg        clk, reset, we;
    reg  [2:0] wa, ra1, ra2;
    reg  [7:0] data;
    wire [7:0] data_read1, data_read2;

    integer total, fails;

    regfile dut (
        .clk(clk), .reset(reset), .data(data), .we(we), .wa(wa),
        .ra1(ra1), .ra2(ra2),
        .data_read1(data_read1), .data_read2(data_read2)
    );

    initial clk = 0;
    always #5 clk = ~clk;          // rising edges at 5, 15, 25, ...

    // Compare both read ports against expected values
    task check(
        input integer row,
        input [2:0]   a1, a2,
        input [7:0]   e1, e2
    );
    begin
        ra1 = a1; ra2 = a2;
        #1;
        total = total + 1;
        if (data_read1 !== e1 || data_read2 !== e2) begin
            fails = fails + 1;
            $display("FAIL Test %0d: ra1=%0d ra2=%0d", row, a1, a2);
            $display("     got: rd1=%h rd2=%h", data_read1, data_read2);
            $display("     exp: rd1=%h rd2=%h", e1, e2);
        end
    end
    endtask

    // One full write cycle (we=1 for one rising edge)
    task write_reg(input [2:0] w, input [7:0] d);
    begin
        @(negedge clk);
        we = 1; wa = w; data = d;
        @(posedge clk); #1;
        we = 0;
    end
    endtask

    // One clock edge with we=0 but a new address and data on the inputs
    task idle_cycle(input [2:0] w, input [7:0] d);
    begin
        @(negedge clk);
        we = 0; wa = w; data = d;
        @(posedge clk); #1;
    end
    endtask

    // Synchronous reset for one clock edge
    task do_reset;
    begin
        @(negedge clk);
        reset = 1;
        @(posedge clk); #1;
        reset = 0;
    end
    endtask

    initial begin
        total = 0; fails = 0;
        reset = 0; we = 0; wa = 0; data = 0; ra1 = 0; ra2 = 0;

        do_reset;

        // 1-4: everything reads 0 after reset
        check( 1, 0, 1, 8'h00, 8'h00);
        check( 2, 2, 3, 8'h00, 8'h00);
        check( 3, 4, 5, 8'h00, 8'h00);
        check( 4, 6, 7, 8'h00, 8'h00);

        // 5-6: write r1, r2 and read back
        write_reg(3'd1, 8'hA5);
        check( 5, 1, 0, 8'hA5, 8'h00);
        write_reg(3'd2, 8'h3C);
        check( 6, 1, 2, 8'hA5, 8'h3C);

        // 7-9: write r3..r7 with distinct values, check all, earlier ones intact
        write_reg(3'd3, 8'h11);
        write_reg(3'd4, 8'h22);
        write_reg(3'd5, 8'h33);
        write_reg(3'd6, 8'h44);
        write_reg(3'd7, 8'h55);
        check( 7, 3, 4, 8'h11, 8'h22);
        check( 8, 5, 6, 8'h33, 8'h44);
        check( 9, 7, 1, 8'h55, 8'hA5);

        // 10-11: writing r0 must have no effect
        write_reg(3'd0, 8'hFF);
        check(10, 0, 0, 8'h00, 8'h00);
        check(11, 0, 1, 8'h00, 8'hA5);

        // 12-13: we=0 must not write; both ports on the same register
        idle_cycle(3'd1, 8'hEE);
        check(12, 1, 1, 8'hA5, 8'hA5);
        check(13, 2, 2, 8'h3C, 8'h3C);

        // 14: overwrite r1
        write_reg(3'd1, 8'h5A);
        check(14, 1, 2, 8'h5A, 8'h3C);

        // 15-16: write-through (read the register being written, before and after the edge)
        @(negedge clk);
        we = 1; wa = 3'd4; data = 8'h99;
        check(15, 4, 3, 8'h99, 8'h11);      // before the edge: new data via bypass
        @(posedge clk); #1;
        we = 0;
        check(16, 4, 3, 8'h99, 8'h11);      // after the edge: stored value

        // 17: write-through on r0 must still read 0
        @(negedge clk);
        we = 1; wa = 3'd0; data = 8'hFF;
        check(17, 0, 5, 8'h00, 8'h33);
        @(posedge clk); #1;
        we = 0;

        // 18-20: reset clears everything
        do_reset;
        check(18, 1, 2, 8'h00, 8'h00);
        check(19, 3, 4, 8'h00, 8'h00);
        check(20, 5, 7, 8'h00, 8'h00);

        $display("=====================================");
        $display("DONE: %0d tests, %0d failed", total, fails);
        $display("=====================================");
        $finish;
    end

endmodule