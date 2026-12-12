module mux(
    input a,b,c,d,
    input [1:0]sel,
    output reg y
);

always @ (*)
begin

case(sel)

2'b00 : y=a;
2'b01 : y=b;
2'b10 : y=c;
2'b11 : y=d;
default : y=0;
endcase
end

endmodule

TESTBENCH CODE

module testbench_mux;

reg a_tb,b_tb,c_tb,d_tb;
reg [1:0] sel;
wire y_tb;

mux u1(a_tb,b_tb,c_tb,d_tb,sel,y_tb);
initial begin
a=0;b=0;#10;
$display
end
endmodule





module and_tb;

    reg a, b;       // Inputs to the AND gate (we control these)
    wire y;         // Output from the AND gate (we observe this)

    // Connect our testbench signals to the AND gate module
    and_gate dut (
        .a(a),
        .b(b),
        .y(y)
    );

    // Run test cases one by one
    initial begin
        a = 0; b = 0; #10;
        $display("a=%b b=%b -> y=%b", a, b, y);

        a = 0; b = 1; #10;
        $display("a=%b b=%b -> y=%b", a, b, y);

        a = 1; b = 0; #10;
        $display("a=%b b=%b -> y=%b", a, b, y);

        a = 1; b = 1; #10;
        $display("a=%b b=%b -> y=%b", a, b, y);

        $finish;
    end

endmodule






