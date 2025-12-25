module data_mem (
    input clk,
    input mem_write,
    input mem_read,
    input [15:0] addr,
    input [15:0] write_data,
    output reg [15:0] read_data
);
    reg [7:0] mem [0:31];

    initial begin
        mem[0] = 8'h11;
        mem[1] = 8'h00;
        mem[2] = 8'h22;
        mem[3] = 8'h20;
        mem[4] = 8'h00;
    end

    always @(*) begin
        if (mem_read)
            read_data = {mem[addr+1], mem[addr]};
        else
            read_data = 16'b0;
    end

    always @(posedge clk) begin
        if (mem_write) begin
            mem[addr]   <= write_data[7:0];
            mem[addr+1] <= write_data[15:8];
        end
    end
endmodule
