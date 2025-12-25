module id_ex_reg (
    input clk,
    input rst,

    // Control signals
    input        reg_dst_in,
    input        alu_src_in,
    input        mem_to_reg_in,
    input        reg_write_in,
    input        mem_read_in,
    input        mem_write_in,
    input  [2:0] alu_ctrl_in,

    // Data signals
    input  [15:0] pc_plus1_in,
    input  [15:0] rd1_in,
    input  [15:0] rd2_in,
    input  [15:0] imm_ext_in,
    input  [2:0]  rs_in,
    input  [2:0]  rt_in,
    input  [2:0]  rd_in,

    // Outputs
    output reg        reg_dst_out,
    output reg        alu_src_out,
    output reg        mem_to_reg_out,
    output reg        reg_write_out,
    output reg        mem_read_out,
    output reg        mem_write_out,
    output reg [2:0]  alu_ctrl_out,

    output reg [15:0] pc_plus1_out,
    output reg [15:0] rd1_out,
    output reg [15:0] rd2_out,
    output reg [15:0] imm_ext_out,
    output reg [2:0]  rs_out,
    output reg [2:0]  rt_out,
    output reg [2:0]  rd_out
);
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            reg_dst_out    <= 1'b0;
            alu_src_out    <= 1'b0;
            mem_to_reg_out <= 1'b0;
            reg_write_out  <= 1'b0;
            mem_read_out   <= 1'b0;
            mem_write_out  <= 1'b0;
            alu_ctrl_out   <= 3'b000;

            pc_plus1_out   <= 16'b0;
            rd1_out        <= 16'b0;
            rd2_out        <= 16'b0;
            imm_ext_out    <= 16'b0;
            rs_out         <= 3'b000;
            rt_out         <= 3'b000;
            rd_out         <= 3'b000;
        end else begin
            reg_dst_out    <= reg_dst_in;
            alu_src_out    <= alu_src_in;
            mem_to_reg_out <= mem_to_reg_in;
            reg_write_out  <= reg_write_in;
            mem_read_out   <= mem_read_in;
            mem_write_out  <= mem_write_in;
            alu_ctrl_out   <= alu_ctrl_in;

            pc_plus1_out   <= pc_plus1_in;
            rd1_out        <= rd1_in;
            rd2_out        <= rd2_in;
            imm_ext_out    <= imm_ext_in;
            rs_out         <= rs_in;
            rt_out         <= rt_in;
            rd_out         <= rd_in;
        end
    end
endmodule
