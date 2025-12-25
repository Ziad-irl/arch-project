module instr_mem (
    input [15:0] addr,
    output [15:0] instr
);
    reg [15:0] mem [0:31];

    initial begin
        // Example program (you will replace later)
        mem[0] = 16'b1000_000_001_000000; // LW R1, 0(R0)
        mem[1] = 16'b1000_000_010_000010; // LW R2, 2(R0)
        mem[2] = 16'b0000_001_010_011_000; // ADD R3,R1,R2
        mem[3] = 16'b0000_001_010_100_001; // OR R4,R1,R2
        mem[4] = 16'b1001_000_011_000101; // SW R3,5(R0)
        mem[5] = 16'b1001_000_100_000111; // SW R4,7(R0)
    end

    assign instr = mem[addr];
endmodule
