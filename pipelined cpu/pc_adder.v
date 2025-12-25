module pc_adder (
    input [15:0] pc,
    output [15:0] pc_plus1
);
    assign pc_plus1 = pc + 16'd1;
endmodule
