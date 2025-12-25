module alu (
    input [15:0] a,
    input [15:0] b,
    input [2:0] alu_ctrl,
    output reg [15:0] result
);
    always @(*) begin
        case (alu_ctrl)
            3'b000: result = a + b; // ADD
            3'b001: result = a | b; // OR
            default: result = 16'b0;
        endcase
    end
endmodule
