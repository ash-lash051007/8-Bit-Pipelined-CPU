module regfile(
    input clk,
    input reset,
    input [7:0] data,
    input we,
    input [2:0] wa,
    input [2:0] ra1,
    input [2:0] ra2,
    output [7:0] data_read1,
    output [7:0] data_read2
);

reg [7:0] regs [0:7];

assign data_read1 = (ra1==0)? 8'b0 : (we && wa==ra1) ? data : regs[ra1];
assign data_read2 = (ra2==0)? 8'b0 : (we && wa==ra2) ? data : regs[ra2];

always @(posedge clk) begin
    //regs[0] <= 8'b0;   (was redundant)
    integer i;
    if (reset) begin
        for (i=0;i<8;i=i+1) begin
            regs[i] <= 0;
        end
    end
    else begin
        if(we && wa!=0) begin
            regs[wa]<=data;
        end
    end
end
endmodule