`timescale 1ns / 1ps

// Instruction Fetch stage (Lab 4, Fig. 2)
// PC next = jump ? jump_address : (branch_taken ? branch_address : pc_plus4)
// PC only updates when en = 1 (en comes from Data_Hazard, active low stall).
module IF_pipe_stage (
    input clk, reset,
    input en,
    input [9:0] branch_address,
    input [9:0] jump_address,
    input branch_taken,
    input jump,
    output [9:0] pc_plus4,
    output [31:0] instr
    );

    reg  [9:0] pc;
    wire [9:0] branch_mux_out;
    wire [9:0] pc_next;

    assign pc_plus4 = pc + 10'd4;

    // branch mux: 0 = pc+4, 1 = branch address
    assign branch_mux_out = branch_taken ? branch_address : pc_plus4;
    // jump mux: 0 = branch mux output, 1 = jump address
    assign pc_next = jump ? jump_address : branch_mux_out;

    // PC register with enable
    always @(posedge clk or posedge reset)
    begin
        if (reset)
            pc <= 10'd0;
        else if (en)
            pc <= pc_next;
    end

    // Instruction memory from Lab 2 (byte-addressed, uses read_addr[9:2] internally)
    instruction_mem im (
        .read_addr(pc),
        .data(instr)
    );

endmodule
