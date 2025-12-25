module reg_file (
    input clk,
    input reg_write,
    input [2:0] rs,
    input [2:0] rt,
    input [2:0] rd,
    input [15:0] write_data,
    output [15:0] read_data1,
    output [15:0] read_data2
);
    reg [15:0] regs [0:7];

    integer i;

    // Avoid X-propagation in simulation and match the common convention that R0 is hard-wired to 0.
    initial begin
        for (i = 0; i < 8; i = i + 1)
            regs[i] = 16'b0;
    end

    assign read_data1 = regs[rs];
    assign read_data2 = regs[rt];

    always @(posedge clk) begin
        if (reg_write && (rd != 3'd0))
            regs[rd] <= write_data;

        // Keep R0 constant 0
        regs[3'd0] <= 16'b0;
    end
endmodule
