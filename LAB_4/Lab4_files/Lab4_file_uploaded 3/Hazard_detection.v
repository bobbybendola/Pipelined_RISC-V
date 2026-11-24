`timescale 1ns / 1ps


module Hazard_detection(
    input id_ex_mem_read,
    input [4:0]id_ex_destination_reg,
    input [4:0] if_id_rs, if_id_rt,
    input branch_taken, jump,
    output reg Data_Hazard,
    output reg IF_Flush
    );
    
    always @(*)  
    begin
        // Load-use hazard: Data_Hazard is active low (0 = stall 1 cycle)
        if ((id_ex_mem_read == 1'b1) &&
            ((id_ex_destination_reg == if_id_rs) || (id_ex_destination_reg == if_id_rt)))
            Data_Hazard = 1'b0;
        else
            Data_Hazard = 1'b1;

        // Control hazard: flush IF/ID when a branch is taken or a jump is decoded
        IF_Flush = branch_taken | jump;
    end
endmodule
