module single_cycle_cpuc (
    input clk,
    input rst
);
    wire [15:0] pc, pc_next, instr;
    wire [15:0] rd1, rd2, alu_b, alu_result;
    wire [15:0] mem_data, write_data, imm_ext;
    wire [2:0] write_reg;
    wire reg_dst, alu_src, mem_to_reg;
    wire reg_write, mem_read, mem_write;
    wire [2:0] alu_ctrl;

    wire [3:0] opcode;
    wire [2:0] rs, rt, rd, funct;
    wire [5:0] imm6;

    pc PC(clk, rst, pc_next, pc);
    pc_adder ADD(pc, pc_next);
    instr_mem IM(pc, instr);

    decoder DEC(instr, opcode, rs, rt, rd, funct, imm6);

    control CU(opcode, funct,
               reg_dst, alu_src, mem_to_reg,
               reg_write, mem_read, mem_write, alu_ctrl);

    reg_file RF(clk, reg_write,
                rs, rt, write_reg,
                write_data, rd1, rd2);

    sign_ext SE(imm6, imm_ext);

    assign alu_b = alu_src ? imm_ext : rd2;

    alu ALU(rd1, alu_b, alu_ctrl, alu_result);

    data_mem DM(clk, mem_write, mem_read,
                alu_result, rd2, mem_data);

    assign write_reg = reg_dst ? rd : rt;
    assign write_data = mem_to_reg ? mem_data : alu_result;
endmodule
