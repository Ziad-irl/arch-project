module sign_ext (
    input [5:0] imm,
    output [15:0] imm_ext
);
    assign imm_ext = {{10{imm[5]}}, imm};
endmodule
