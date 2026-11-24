`timescale 1ns / 1ps

module EX_pipe_stage(
    input [31:0] id_ex_instr,
    input [31:0] reg1, reg2,
    input [31:0] id_ex_imm_value,
    input [31:0] ex_mem_alu_result,
    input [31:0] mem_wb_write_back_result,
    input id_ex_alu_src,
    input [1:0] id_ex_alu_op,
    input [1:0] Forward_A, Forward_B,
    output [31:0] alu_in2_out,
    output [31:0] alu_result
    );
    
    wire [31:0] alu_in1;
    wire [31:0] alu_in2;
    wire [3:0]  alu_control;
    wire        zero;

    // Forwarding muxes: 00 = reg file, 01 = MEM/WB, 10 = EX/MEM
    mux4 #(.mux_width(32)) fwd_a_mux (
        .a(reg1), .b(mem_wb_write_back_result), .c(ex_mem_alu_result), .d(32'd0),
        .sel(Forward_A), .y(alu_in1)
    );

    mux4 #(.mux_width(32)) fwd_b_mux (
        .a(reg2), .b(mem_wb_write_back_result), .c(ex_mem_alu_result), .d(32'd0),
        .sel(Forward_B), .y(alu_in2_out)   // forwarded rt value (also the store data)
    );

    // ALU source mux: 0 = forwarded reg2, 1 = immediate
    mux2 #(.mux_width(32)) alu_src_mux (
        .a(alu_in2_out), .b(id_ex_imm_value), .sel(id_ex_alu_src), .y(alu_in2)
    );

    ALUControl alu_ctrl (
        .ALUOp(id_ex_alu_op),
        .Function(id_ex_instr[5:0]),
        .ALU_Control(alu_control)
    );

    ALU alu (
        .a(alu_in1),
        .b(alu_in2),
        .alu_control(alu_control),
        .zero(zero),
        .alu_result(alu_result)
    );
       
endmodule
