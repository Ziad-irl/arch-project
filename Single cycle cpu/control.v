module control (
    input [3:0] opcode,
    input [2:0] funct,
    output reg reg_dst,
    output reg alu_src,
    output reg mem_to_reg,
    output reg reg_write,
    output reg mem_read,
    output reg mem_write,
    output reg [2:0] alu_ctrl
);
    always @(*) begin
        // Default
        reg_dst = 0; alu_src = 0; mem_to_reg = 0;
        reg_write = 0; mem_read = 0; mem_write = 0;
        alu_ctrl = 3'b000;

        case (opcode)
            4'b0000: begin // R-Type
                reg_dst = 1;
                reg_write = 1;
                alu_ctrl = funct;
            end

            4'b1000: begin // LW
                alu_src = 1;
                mem_to_reg = 1;
                reg_write = 1;
                mem_read = 1;
                alu_ctrl = 3'b000;
            end

            4'b1001: begin // SW
                alu_src = 1;
                mem_write = 1;
                alu_ctrl = 3'b000;
            end
        endcase
    end
endmodule
