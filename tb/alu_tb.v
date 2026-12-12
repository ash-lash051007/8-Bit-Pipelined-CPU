`timescale 1ns/1ps

module alu_tb;

    reg  [7:0] a, b;
    reg  [2:0] op;
    wire [7:0] result;
    wire       Z, N, C, V;

    integer total, fails;

    localparam ALU_ADD = 3'b000;
    localparam ALU_SUB = 3'b001;
    localparam ALU_AND = 3'b010;
    localparam ALU_OR  = 3'b011;
    localparam ALU_XOR = 3'b100;
    localparam ALU_SLL = 3'b101;
    localparam ALU_SRL = 3'b110;
    localparam ALU_SRA = 3'b111;

    alu dut (
        .a(a), .b(b), .op(op),
        .result(result), .Z(Z), .N(N), .C(C), .V(V)
    );

    // Apply one test, wait for outputs to settle, compare with expected values
    task test(
        input integer row,
        input [2:0]   t_op,
        input [7:0]   t_a, t_b,
        input [7:0]   e_res,
        input         e_Z, e_N, e_C, e_V
    );
    begin
        op = t_op; a = t_a; b = t_b;
        #5;
        total = total + 1;
        if (result !== e_res || Z !== e_Z || N !== e_N || C !== e_C || V !== e_V) begin
            fails = fails + 1;
            $display("FAIL Test %0d: op=%b a=%b b=%b", row, t_op, t_a, t_b);
            $display("     got: res=%b Z=%b N=%b C=%b V=%b", result, Z, N, C, V);
            $display("     exp: res=%b Z=%b N=%b C=%b V=%b", e_res, e_Z, e_N, e_C, e_V);
        end
        #5;
    end
    endtask

    initial begin
        total = 0;
        fails = 0;

        // --- ADD ---
        test( 1, ALU_ADD, 8'b0000_0000, 8'b0000_0000, 8'b0000_0000, 1,0,0,0);
        test( 2, ALU_ADD, 8'b0001_1001, 8'b0001_0001, 8'b0010_1010, 0,0,0,0);
        test( 3, ALU_ADD, 8'b1100_1000, 8'b0110_0100, 8'b0010_1100, 0,0,1,0);
        test( 4, ALU_ADD, 8'b0111_1111, 8'b0000_0001, 8'b1000_0000, 0,1,0,1);
        test( 5, ALU_ADD, 8'b1111_1111, 8'b0000_0001, 8'b0000_0000, 1,0,1,0);
        test( 6, ALU_ADD, 8'b1000_0000, 8'b1000_0000, 8'b0000_0000, 1,0,1,1);
        test( 7, ALU_ADD, 8'b1011_0110, 8'b0101_1011, 8'b0001_0001, 0,0,1,0);
        test( 8, ALU_ADD, 8'b1111_1101, 8'b1111_1011, 8'b1111_1000, 0,1,1,0);

        // --- SUB ---
        test( 9, ALU_SUB, 8'b0110_0100, 8'b0011_0010, 8'b0011_0010, 0,0,1,0);
        test(10, ALU_SUB, 8'b0000_0011, 8'b0000_0101, 8'b1111_1110, 0,1,0,0);
        test(11, ALU_SUB, 8'b0000_0101, 8'b0000_0101, 8'b0000_0000, 1,0,1,0);
        test(12, ALU_SUB, 8'b1000_0000, 8'b0000_0001, 8'b0111_1111, 0,0,1,1);
        test(13, ALU_SUB, 8'b0111_1111, 8'b1111_1111, 8'b1000_0000, 0,1,0,1);
        test(14, ALU_SUB, 8'b0000_0000, 8'b0000_0001, 8'b1111_1111, 0,1,0,0);
        test(15, ALU_SUB, 8'b1100_1000, 8'b0110_0100, 8'b0110_0100, 0,0,1,1);

        // --- AND / OR / XOR (C=0, V=0) ---
        test(16, ALU_AND, 8'b1010_1010, 8'b0101_0101, 8'b0000_0000, 1,0,0,0);
        test(17, ALU_AND, 8'b1111_0000, 8'b1010_1010, 8'b1010_0000, 0,1,0,0);
        test(18, ALU_AND, 8'b1111_1111, 8'b0000_1111, 8'b0000_1111, 0,0,0,0);
        test(19, ALU_OR,  8'b1010_1010, 8'b0101_0101, 8'b1111_1111, 0,1,0,0);
        test(20, ALU_OR,  8'b0011_0000, 8'b0000_1100, 8'b0011_1100, 0,0,0,0);
        test(21, ALU_XOR, 8'b1111_0000, 8'b1010_1010, 8'b0101_1010, 0,0,0,0);
        test(22, ALU_XOR, 8'b1010_1010, 8'b1010_1010, 8'b0000_0000, 1,0,0,0);

        // --- SLL ---
        test(23, ALU_SLL, 8'b0000_0011, 8'b0000_0010, 8'b0000_1100, 0,0,0,0);
        test(24, ALU_SLL, 8'b1111_1111, 8'b0000_0000, 8'b1111_1111, 0,1,0,0);
        test(25, ALU_SLL, 8'b0000_0001, 8'b0000_0111, 8'b1000_0000, 0,1,0,0);
        test(26, ALU_SLL, 8'b1100_0001, 8'b0000_0001, 8'b1000_0010, 0,1,0,0);
        test(27, ALU_SLL, 8'b0100_0000, 8'b0000_0010, 8'b0000_0000, 1,0,0,0);
        test(28, ALU_SLL, 8'b0000_0011, 8'b0000_1010, 8'b0000_1100, 0,0,0,0);

        // --- SRL ---
        test(29, ALU_SRL, 8'b1111_0000, 8'b0000_0010, 8'b0011_1100, 0,0,0,0);
        test(30, ALU_SRL, 8'b1000_0001, 8'b0000_0001, 8'b0100_0000, 0,0,0,0);
        test(31, ALU_SRL, 8'b1000_0000, 8'b0000_0111, 8'b0000_0001, 0,0,0,0);
        test(32, ALU_SRL, 8'b1111_1111, 8'b0000_0000, 8'b1111_1111, 0,1,0,0);
        test(33, ALU_SRL, 8'b0000_0001, 8'b0000_0001, 8'b0000_0000, 1,0,0,0);

        // --- SRA ---
        test(34, ALU_SRA, 8'b1111_0000, 8'b0000_0010, 8'b1111_1100, 0,1,0,0);
        test(35, ALU_SRA, 8'b1000_0001, 8'b0000_0001, 8'b1100_0000, 0,1,0,0);
        test(36, ALU_SRA, 8'b1000_0000, 8'b0000_0111, 8'b1111_1111, 0,1,0,0);
        test(37, ALU_SRA, 8'b0111_0000, 8'b0000_0010, 8'b0001_1100, 0,0,0,0);
        test(38, ALU_SRA, 8'b1111_1111, 8'b0000_0011, 8'b1111_1111, 0,1,0,0);
        test(39, ALU_SRA, 8'b0000_0001, 8'b0000_0001, 8'b0000_0000, 1,0,0,0);
        test(40, ALU_SRA, 8'b1000_0000, 8'b0000_0000, 8'b1000_0000, 0,1,0,0);

        $display("=====================================");
        $display("DONE: %0d tests, %0d failed", total, fails);
        $display("=====================================");
        $finish;
    end

endmodule