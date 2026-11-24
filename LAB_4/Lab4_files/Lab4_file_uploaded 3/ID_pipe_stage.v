`timescale 1ns / 1ps

// Instruction Decode stage (Lab 4, Fig. 4)
module ID_pipe_stage(
    input  clk, reset,
    input  [9:0] pc_plus4,
    input  [31:0] instr,
    input  mem_wb_reg_write,
    input  [4:0] mem_wb_write_reg_addr,
    input  [31:0] mem_wb_write_back_data,
    input  Data_Hazard,
    input  Control_Hazard,
    output [31:0] reg1, reg2,
    output [31:0] imm_value,
    output [9:0] branch_address,
    output [9:0] jump_address,
    output branch_taken,
    output [4:0] destination_reg,
    output mem_to_reg,
    output [1:0] alu_op,
    output mem_read,
    output mem_write,
    output alu_src,
    output reg_write,
    output jump
    );

    // ---------------- Control unit ----------------
    wire reg_dst, c_mem_to_reg, c_mem_read, c_mem_write, c_alu_src, c_reg_write, branch;
    wire [1:0] c_alu_op;

    control ctrl (
        .reset(reset),
        .opcode(instr[31:26]),
        .reg_dst(reg_dst),
        .mem_to_reg(c_mem_to_reg),
        .alu_op(c_alu_op),
        .mem_read(c_mem_read),
        .mem_write(c_mem_write),
        .alu_src(c_alu_src),
        .reg_write(c_reg_write),
        .branch(branch),
        .jump(jump)
    );

    // Data_Hazard is active low (0 = stall), so invert it, then OR with Control_Hazard.
    // When asserted, the control signals going to EX/MEM/WB are zeroed (NOP bubble).
    // jump and branch are NOT zeroed (they act in this stage).
    wire control_hazard = ~Data_Hazard | Control_Hazard;

    mux2 #(.mux_width(7)) ctrl_flush_mux (
        .a({c_mem_to_reg, c_alu_op, c_mem_read, c_mem_write, c_alu_src, c_reg_write}),
        .b(7'b0),
        .sel(control_hazard),
        .y({mem_to_reg, alu_op, mem_read, mem_write, alu_src, reg_write})
    );

    // ---------------- Register file ----------------
    // Writes on negedge clk (WB writes in 2nd half of cycle, ID reads in 1st half)
    register_file reg_file (
        .clk(clk),
        .reset(reset),
        .reg_write_en(mem_wb_reg_write),
        .reg_write_dest(mem_wb_write_reg_addr),
        .reg_write_data(mem_wb_write_back_data),
        .reg_read_addr_1(instr[25:21]),
        .reg_read_addr_2(instr[20:16]),
        .reg_read_data_1(reg1),
        .reg_read_data_2(reg2)
    );

    // ---------------- Sign extend ----------------
    sign_extend sign_ext (
        .sign_ex_in(instr[15:0]),
        .sign_ex_out(imm_value)
    );

    // ---------------- Destination register mux ----------------
    // reg_dst = 0 -> rt (instr[20:16]),  reg_dst = 1 -> rd (instr[15:11])
    mux2 #(.mux_width(5)) dest_mux (
        .a(instr[20:16]),
        .b(instr[15:11]),
        .sel(reg_dst),
        .y(destination_reg)
    );

    // ---------------- Branch / jump address ----------------
    // branch address = pc+4 + (sign-extended imm << 2), truncated to 10 bits
    assign branch_address = pc_plus4 + {imm_value[7:0], 2'b00};

    // jump address = instr[25:0] << 2, truncated to 10 bits
    assign jump_address = {instr[7:0], 2'b00};

    // ---------------- Equality test + branch decision ----------------
    wire equal = ((reg1 ^ reg2) == 32'd0) ? 1'b1 : 1'b0;
    assign branch_taken = branch & equal;

endmodule
