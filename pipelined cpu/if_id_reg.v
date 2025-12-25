module if_id_reg (
    input clk,
    input rst,
    input enable,
    input flush,
    input  [15:0] pc_plus1_in,
    input  [15:0] instr_in,
    output reg [15:0] pc_plus1_out,
    output reg [15:0] instr_out
);
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            pc_plus1_out <= 16'b0;
            instr_out    <= 16'b0;
        end else if (flush) begin
            pc_plus1_out <= 16'b0;
            instr_out    <= 16'b0;
        end else if (enable) begin
            pc_plus1_out <= pc_plus1_in;
            instr_out    <= instr_in;
        end
    end
endmodule
