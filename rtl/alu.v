module alu(
    input  [7:0] a,
    input  [7:0] b,
    input  [2:0] op,
    output reg [7:0] result,
    output reg Z, N, C, V
);

    localparam ALU_ADD = 3'b000;
    localparam ALU_SUB = 3'b001;
    localparam ALU_AND = 3'b010;
    localparam ALU_OR  = 3'b011;
    localparam ALU_XOR = 3'b100;
    localparam ALU_SLL = 3'b101;
    localparam ALU_SRL = 3'b110;
    localparam ALU_SRA = 3'b111;

    always @(*) begin

        result = 8'b0;
        C      = 1'b0;
        V      = 1'b0;

        case (op)
            ALU_ADD: begin
                {C, result} = a + b;
                V = (a[7] & b[7] & ~result[7]) | (~a[7] & ~b[7] & result[7]);
            end

            ALU_SUB: begin
                {C, result} = a - b;
                C = ~C; 
                V = (a[7] & ~b[7] & ~result[7]) | (~a[7] & b[7] & result[7]);
            end

            ALU_AND: result = a & b;
            ALU_OR:  result = a | b;
            ALU_XOR: result = a ^ b;
            ALU_SLL: result = a << b[2:0];
            ALU_SRL: result = a >> b[2:0];
            ALU_SRA: result = $signed(a) >>> b[2:0];

            default: begin
                result = 8'b0;
                C      = 1'b0;
                V      = 1'b0;
            end
        endcase

        Z = (result == 8'b0);
        N = result[7];
    end

endmodule