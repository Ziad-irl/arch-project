module hazard_unit (
    input        id_ex_mem_read,
    input  [2:0] id_ex_rt,
    input  [2:0] if_id_rs,
    input  [2:0] if_id_rt,
    output reg   pc_write,
    output reg   if_id_write,
    output reg   id_ex_flush
);
    // Classic load-use hazard detection:
    // If the instruction in EX is a load (MemRead=1) and its destination register (rt)
    // matches either source register of the instruction in ID, stall.

    always @(*) begin
        pc_write    = 1'b1;
        if_id_write = 1'b1;
        id_ex_flush = 1'b0;

        if (id_ex_mem_read && ((id_ex_rt == if_id_rs) || (id_ex_rt == if_id_rt)) && (id_ex_rt != 3'd0)) begin
            pc_write    = 1'b0;
            if_id_write = 1'b0;
            id_ex_flush = 1'b1;
        end
    end
endmodule
