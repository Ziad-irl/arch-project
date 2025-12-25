`timescale 1ns/1ps

module tb_pipelined_cpu;
    localparam integer CLK_PERIOD_NS = 20;

    reg clk;
    reg rst;

    // DUT
    pipelined_cpu dut (
        .clk(clk),
        .rst(rst)
    );

    // Clock generator
    initial begin
        clk = 1'b0;
        forever #(CLK_PERIOD_NS/2) clk = ~clk;
    end

    // Waveform dump (for GTKWave/Icarus)
    initial begin
        $dumpfile("pipelined_cpu.vcd");
        $dumpvars(0, tb_pipelined_cpu);
    end

    integer cycle;
    initial begin
        rst = 1'b1;
        #(CLK_PERIOD_NS);
        rst = 1'b0;

        // Run more cycles than single-cycle to allow pipeline to fill/drain.
        for (cycle = 0; cycle < 20; cycle = cycle + 1) begin
            @(negedge clk);
            if (cycle < 14) begin
                $display("T=%0t ns | cyc=%0d | IF: PC=%0d instr=0x%04h | ID: instr=0x%04h rs=%0d rt=%0d rd=%0d | EX: rs=%0d rt=%0d rd=%0d memR=%b fA=%b fB=%b | WB: we=%b wreg=%0d wdata=0x%04h",
                         $time, cycle,
                         dut.pc_if,
                         dut.instr_if,
                         dut.instr_id,
                         dut.rs_id,
                         dut.rt_id,
                         dut.rd_id,
                         dut.rs_ex,
                         dut.rt_ex,
                         dut.rd_ex,
                         dut.mem_read_ex,
                         dut.forward_a,
                         dut.forward_b,
                         dut.reg_write_wb,
                         dut.write_reg_wb,
                         dut.write_data_wb);
            end
        end

        #1;

        // Same checks as the single-cycle TB.
        if (dut.DM.mem[5] !== 8'h33 || dut.DM.mem[6] !== 8'h20) begin
            $display("FAIL: Expected DM[5]=0x33 and DM[6]=0x20, got DM[5]=0x%02h DM[6]=0x%02h",
                     dut.DM.mem[5], dut.DM.mem[6]);
            $display("DBG: R1=0x%04h R2=0x%04h R3=0x%04h R4=0x%04h",
                     dut.RF.regs[1], dut.RF.regs[2], dut.RF.regs[3], dut.RF.regs[4]);
            $finish(1);
        end

        if (dut.DM.mem[7] !== 8'h33 || dut.DM.mem[8] !== 8'h20) begin
            $display("FAIL: Expected DM[7]=0x33 and DM[8]=0x20, got DM[7]=0x%02h DM[8]=0x%02h",
                     dut.DM.mem[7], dut.DM.mem[8]);
            $display("DBG: R1=0x%04h R2=0x%04h R3=0x%04h R4=0x%04h",
                     dut.RF.regs[1], dut.RF.regs[2], dut.RF.regs[3], dut.RF.regs[4]);
            $finish(1);
        end

        $display("PASS: pipelined_cpu stores match expected results. Waveform written to pipelined_cpu.vcd");
        $finish(0);
    end

endmodule
