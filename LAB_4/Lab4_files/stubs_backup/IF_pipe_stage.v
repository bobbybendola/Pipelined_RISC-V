`timescale 1ns / 1ps


    module IF_pipe_stage(
    input clk, reset,
    input en,
    input [9:0] branch_address,
    input [9:0] jump_address,
    input branch_taken,
    input jump,
    output [9:0] pc_plus4,
    output [31:0] instr
    );
    
// write your code here
 reg  [9:0] pc;
   wire [9:0] branch_mux_out;
   wire [9:0] pc_next;

   assign pc_plus4 = pc + 10'd4;

   // 0 = pc+4, 1 = branch address
   assign branch_mux_out = branch_taken ? branch_address : pc_plus4;
   // 0 = branch mux output, 1 = jump address
   assign pc_next = jump ? jump_address : branch_mux_out;

   // PC register with enable
   always @(posedge clk or posedge reset)
   begin
       if (reset)
           pc <= 10'd0;
       else if (en)
           pc <= pc_next;
   end

   // Instruction memory from Lab 2 
   instruction_mem im (
       .read_addr(pc),
       .data(instr)
   );
           
endmodule
