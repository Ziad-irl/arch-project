module pipelined_cpu (
    input clk,
    input rst
);
    // =========================
    // IF stage
    // =========================
    wire [15:0] pc_if, pc_next_if, pc_plus1_if;
    wire [15:0] instr_if;

    // =========================
    // IF/ID pipeline
    // =========================
    wire        if_id_write;
    wire [15:0] pc_plus1_id;
    wire [15:0] instr_id;

    // =========================
    // ID stage decode
    // =========================
    wire [3:0] opcode_id;
    wire [2:0] rs_id, rt_id, rd_id, funct_id;
    wire [5:0] imm6_id;

    // Control from CU (ID stage)
    wire reg_dst_id, alu_src_id, mem_to_reg_id;
    wire reg_write_id, mem_read_id, mem_write_id;
    wire [2:0] alu_ctrl_id;

    // Register file reads (combinational)
    wire [15:0] rd1_id_raw, rd2_id_raw;
    wire [15:0] rd1_id, rd2_id;

    wire [15:0] imm_ext_id;

    // =========================
    // ID/EX pipeline
    // =========================
    wire reg_dst_ex, alu_src_ex, mem_to_reg_ex;
    wire reg_write_ex, mem_read_ex, mem_write_ex;
    wire [2:0] alu_ctrl_ex;

    wire [15:0] pc_plus1_ex;
    wire [15:0] rd1_ex, rd2_ex;
    wire [15:0] imm_ext_ex;
    wire [2:0]  rs_ex, rt_ex, rd_ex;

    // =========================
    // EX stage
    // =========================
    wire [1:0] forward_a, forward_b;
    wire [15:0] alu_in_a_raw, alu_in_b_raw;
    reg  [15:0] alu_in_a;
    reg  [15:0] rt_value_ex_fwd; // forwarded value of RT (used for store data and as ALU B before ALUSrc)

    wire [15:0] alu_b_ex;
    wire [15:0] alu_result_ex;
    wire [2:0]  write_reg_ex;

    // =========================
    // EX/MEM pipeline
    // =========================
    wire mem_to_reg_mem, reg_write_mem, mem_read_mem, mem_write_mem;
    wire [15:0] alu_result_mem;
    wire [15:0] store_data_mem;
    wire [2:0]  write_reg_mem;

    // =========================
    // MEM stage
    // =========================
    wire [15:0] mem_data_mem;

    // Forwarding value from the EX/MEM stage:
    // - ALU ops forward their ALU result
    // - Loads forward the memory read data
    wire [15:0] ex_mem_forward_value;

    // =========================
    // MEM/WB pipeline
    // =========================
    wire mem_to_reg_wb, reg_write_wb;
    wire [15:0] mem_data_wb;
    wire [15:0] alu_result_wb;
    wire [2:0]  write_reg_wb;

    // =========================
    // WB stage
    // =========================
    wire [15:0] write_data_wb;

    // =========================
    // Hazard control
    // =========================
    wire pc_write;
    wire id_ex_flush;

    // -------------------------
    // IF: PC, adder, instruction memory
    // -------------------------
    // No branches/jumps: normally next PC = PC + 1. On a stall we hold PC.
    wire [15:0] pc_next_if_gated = pc_write ? pc_plus1_if : pc_if;
    assign pc_next_if = pc_next_if_gated;

    pc PC(clk, rst, pc_next_if, pc_if);
    pc_adder ADD(pc_if, pc_plus1_if);
    instr_mem IM(pc_if, instr_if);

    // IF/ID register
    if_id_reg IFID(
        .clk(clk),
        .rst(rst),
        .enable(if_id_write),
        .flush(1'b0),
        .pc_plus1_in(pc_plus1_if),
        .instr_in(instr_if),
        .pc_plus1_out(pc_plus1_id),
        .instr_out(instr_id)
    );

    // -------------------------
    // ID: decode, control, regfile read, sign-extend
    // -------------------------
    decoder DEC(instr_id, opcode_id, rs_id, rt_id, rd_id, funct_id, imm6_id);

    control CU(opcode_id, funct_id,
               reg_dst_id, alu_src_id, mem_to_reg_id,
               reg_write_id, mem_read_id, mem_write_id, alu_ctrl_id);

    // Regfile: write happens in WB stage
    reg_file RF(
        .clk(clk),
        .reg_write(reg_write_wb),
        .rs(rs_id),
        .rt(rt_id),
        .rd(write_reg_wb),
        .write_data(write_data_wb),
        .read_data1(rd1_id_raw),
        .read_data2(rd2_id_raw)
    );

    // ID-stage bypass: if WB is writing a register that ID is reading in the same cycle,
    // use WB data instead of the reg_file array value.
    assign rd1_id = (reg_write_wb && (write_reg_wb != 3'd0) && (write_reg_wb == rs_id)) ? write_data_wb : rd1_id_raw;
    assign rd2_id = (reg_write_wb && (write_reg_wb != 3'd0) && (write_reg_wb == rt_id)) ? write_data_wb : rd2_id_raw;

    sign_ext SE(imm6_id, imm_ext_id);

    // Hazard detection (load-use stall)
    hazard_unit HAZ(
        .id_ex_mem_read(mem_read_ex),
        .id_ex_rt(rt_ex),
        .if_id_rs(rs_id),
        .if_id_rt(rt_id),
        .pc_write(pc_write),
        .if_id_write(if_id_write),
        .id_ex_flush(id_ex_flush)
    );

    // -------------------------
    // ID/EX register (flush-to-bubble by zeroing control)
    // -------------------------
    wire reg_dst_id2        = id_ex_flush ? 1'b0   : reg_dst_id;
    wire alu_src_id2        = id_ex_flush ? 1'b0   : alu_src_id;
    wire mem_to_reg_id2     = id_ex_flush ? 1'b0   : mem_to_reg_id;
    wire reg_write_id2      = id_ex_flush ? 1'b0   : reg_write_id;
    wire mem_read_id2       = id_ex_flush ? 1'b0   : mem_read_id;
    wire mem_write_id2      = id_ex_flush ? 1'b0   : mem_write_id;
    wire [2:0] alu_ctrl_id2 = id_ex_flush ? 3'b000 : alu_ctrl_id;

    id_ex_reg IDEX(
        .clk(clk),
        .rst(rst),

        .reg_dst_in(reg_dst_id2),
        .alu_src_in(alu_src_id2),
        .mem_to_reg_in(mem_to_reg_id2),
        .reg_write_in(reg_write_id2),
        .mem_read_in(mem_read_id2),
        .mem_write_in(mem_write_id2),
        .alu_ctrl_in(alu_ctrl_id2),

        .pc_plus1_in(pc_plus1_id),
        .rd1_in(rd1_id),
        .rd2_in(rd2_id),
        .imm_ext_in(imm_ext_id),
        .rs_in(rs_id),
        .rt_in(rt_id),
        .rd_in(rd_id),

        .reg_dst_out(reg_dst_ex),
        .alu_src_out(alu_src_ex),
        .mem_to_reg_out(mem_to_reg_ex),
        .reg_write_out(reg_write_ex),
        .mem_read_out(mem_read_ex),
        .mem_write_out(mem_write_ex),
        .alu_ctrl_out(alu_ctrl_ex),

        .pc_plus1_out(pc_plus1_ex),
        .rd1_out(rd1_ex),
        .rd2_out(rd2_ex),
        .imm_ext_out(imm_ext_ex),
        .rs_out(rs_ex),
        .rt_out(rt_ex),
        .rd_out(rd_ex)
    );

    // -------------------------
    // EX: forwarding + ALU + dest reg select
    // -------------------------
    forwarding_unit FWD(
        .ex_mem_reg_write(reg_write_mem),
        .ex_mem_write_reg(write_reg_mem),
        .mem_wb_reg_write(reg_write_wb),
        .mem_wb_write_reg(write_reg_wb),
        .id_ex_rs(rs_ex),
        .id_ex_rt(rt_ex),
        .forward_a(forward_a),
        .forward_b(forward_b)
    );

    // Values available for forwarding
    assign alu_in_a_raw = rd1_ex;
    assign alu_in_b_raw = rd2_ex;

    // WB write data
    assign write_data_wb = mem_to_reg_wb ? mem_data_wb : alu_result_wb;

    // Forward muxes
    always @(*) begin
        case (forward_a)
            2'b10: alu_in_a = ex_mem_forward_value;
            2'b01: alu_in_a = write_data_wb;
            default: alu_in_a = alu_in_a_raw;
        endcase

        case (forward_b)
            2'b10: rt_value_ex_fwd = ex_mem_forward_value;
            2'b01: rt_value_ex_fwd = write_data_wb;
            default: rt_value_ex_fwd = alu_in_b_raw;
        endcase
    end

    // ALU src mux (immediate vs reg)
    assign alu_b_ex = alu_src_ex ? imm_ext_ex : rt_value_ex_fwd;

    alu ALU(
        .a(alu_in_a),
        .b(alu_b_ex),
        .alu_ctrl(alu_ctrl_ex),
        .result(alu_result_ex)
    );

    assign write_reg_ex = reg_dst_ex ? rd_ex : rt_ex;

    // -------------------------
    // EX/MEM
    // -------------------------
    ex_mem_reg EXMEM(
        .clk(clk),
        .rst(rst),

        .mem_to_reg_in(mem_to_reg_ex),
        .reg_write_in(reg_write_ex),
        .mem_read_in(mem_read_ex),
        .mem_write_in(mem_write_ex),

        .alu_result_in(alu_result_ex),
        .store_data_in(rt_value_ex_fwd),
        .write_reg_in(write_reg_ex),

        .mem_to_reg_out(mem_to_reg_mem),
        .reg_write_out(reg_write_mem),
        .mem_read_out(mem_read_mem),
        .mem_write_out(mem_write_mem),

        .alu_result_out(alu_result_mem),
        .store_data_out(store_data_mem),
        .write_reg_out(write_reg_mem)
    );

    // -------------------------
    // MEM
    // -------------------------
    data_mem DM(
        .clk(clk),
        .mem_write(mem_write_mem),
        .mem_read(mem_read_mem),
        .addr(alu_result_mem),
        .write_data(store_data_mem),
        .read_data(mem_data_mem)
    );

    assign ex_mem_forward_value = mem_to_reg_mem ? mem_data_mem : alu_result_mem;

    // -------------------------
    // MEM/WB
    // -------------------------
    mem_wb_reg MEMWB(
        .clk(clk),
        .rst(rst),

        .mem_to_reg_in(mem_to_reg_mem),
        .reg_write_in(reg_write_mem),

        .mem_data_in(mem_data_mem),
        .alu_result_in(alu_result_mem),
        .write_reg_in(write_reg_mem),

        .mem_to_reg_out(mem_to_reg_wb),
        .reg_write_out(reg_write_wb),

        .mem_data_out(mem_data_wb),
        .alu_result_out(alu_result_wb),
        .write_reg_out(write_reg_wb)
    );

endmodule
