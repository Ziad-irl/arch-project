`timescale 1ns/1ps

module tb_single_cycle_cpu;
    localparam integer CLK_PERIOD_NS = 20;

    reg clk;
    reg rst;

    // DUT
    single_cycle_cpu dut (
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
        $dumpfile("single_cycle_cpu.vcd");
        $dumpvars(0, tb_single_cycle_cpu);
    end

    // Reset + run
    integer cycle;
    initial begin
        rst = 1'b1;
        // Hold reset for 1 full clock cycle
        #(CLK_PERIOD_NS);
        rst = 1'b0;

        // Run enough cycles to execute the 6-instruction program
        // (single-cycle CPU => 1 instr per cycle after reset)
        for (cycle = 0; cycle < 8; cycle = cycle + 1) begin
            @(negedge clk);
            // Print key signals once per cycle (after state updates at posedge)
            $display("T=%0t ns | cyc=%0d | PC=%0d (0x%04h) | instr=0x%04h | RegWrite=%b | MemWrite=%b | ALUResult=0x%04h | WBData=0x%04h",
                     $time, cycle,
                     dut.pc, dut.pc,
                     dut.instr,
                     dut.reg_write,
                     dut.mem_write,
                     dut.alu_result,
                     dut.write_data);
        end

        // Self-check the required stores:
        //  LW R1,0(R0) loads 0x0011
        //  LW R2,2(R0) loads 0x2022
        //  ADD => 0x2033, store to 0x05 & 0x06 (little-endian: [5]=0x33, [6]=0x20)
        //  OR  => 0x2033, store to 0x07 & 0x08 (little-endian: [7]=0x33, [8]=0x20)
        #1; // small delay to avoid race with last posedge

        if (dut.DM.mem[5] !== 8'h33 || dut.DM.mem[6] !== 8'h20) begin
            $display("FAIL: Expected DM[5]=0x33 and DM[6]=0x20, got DM[5]=0x%02h DM[6]=0x%02h",
                     dut.DM.mem[5], dut.DM.mem[6]);
            $finish(1);
        end

        if (dut.DM.mem[7] !== 8'h33 || dut.DM.mem[8] !== 8'h20) begin
            $display("FAIL: Expected DM[7]=0x33 and DM[8]=0x20, got DM[7]=0x%02h DM[8]=0x%02h",
                     dut.DM.mem[7], dut.DM.mem[8]);
            $finish(1);
        end

        $display("PASS: Stores match expected results. Waveform written to single_cycle_cpu.vcd");
        $finish(0);
    end

endmodule
