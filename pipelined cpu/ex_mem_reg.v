module ex_mem_reg (
    input clk,
    input rst,

    // Control
    input        mem_to_reg_in,
    input        reg_write_in,
    input        mem_read_in,
    input        mem_write_in,

    // Data
    input  [15:0] alu_result_in,
    input  [15:0] store_data_in,
    input  [2:0]  write_reg_in,

    output reg        mem_to_reg_out,
    output reg        reg_write_out,
    output reg        mem_read_out,
    output reg        mem_write_out,

    output reg [15:0] alu_result_out,
    output reg [15:0] store_data_out,
    output reg [2:0]  write_reg_out
);
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            mem_to_reg_out <= 1'b0;
            reg_write_out  <= 1'b0;
            mem_read_out   <= 1'b0;
            mem_write_out  <= 1'b0;

            alu_result_out <= 16'b0;
            store_data_out <= 16'b0;
            write_reg_out  <= 3'b0;
        end else begin
            mem_to_reg_out <= mem_to_reg_in;
            reg_write_out  <= reg_write_in;
            mem_read_out   <= mem_read_in;
            mem_write_out  <= mem_write_in;

            alu_result_out <= alu_result_in;
            store_data_out <= store_data_in;
            write_reg_out  <= write_reg_in;
        end
    end
endmodule
