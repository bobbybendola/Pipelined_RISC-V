`timescale 1ns / 1ps


module mips_32(
    input clk, reset,  
    output[31:0] result
    );
    
// ---------------------------------------------------------------- wires
// IF
wire [9:0]  pc_plus4;
wire [31:0] instr;
// IF/ID
wire [9:0]  if_id_pc_plus4;
wire [31:0] if_id_instr;
// hazard
wire Data_Hazard, IF_Flush;
// ID
wire [31:0] reg1, reg2, imm_value;
wire [9:0]  branch_address, jump_address;
wire        branch_taken, jump;
wire [4:0]  destination_reg;
wire        mem_to_reg, mem_read, mem_write, alu_src, reg_write;
wire [1:0]  alu_op;
// ID/EX
wire        id_ex_mem_to_reg, id_ex_reg_write, id_ex_mem_read, id_ex_mem_write, id_ex_alu_src;
wire [1:0]  id_ex_alu_op;
wire [31:0] id_ex_reg1, id_ex_reg2, id_ex_imm_value, id_ex_instr;
wire [4:0]  id_ex_destination_reg;
// EX
wire [1:0]  Forward_A, Forward_B;
wire [31:0] alu_in2_out, alu_result;
// EX/MEM
wire        ex_mem_mem_to_reg, ex_mem_reg_write, ex_mem_mem_read, ex_mem_mem_write;
wire [31:0] ex_mem_alu_result, ex_mem_alu_in2_out;
wire [4:0]  ex_mem_destination_reg;
// MEM
wire [31:0] mem_read_data;
// MEM/WB
wire        mem_wb_mem_to_reg, mem_wb_reg_write;
wire [31:0] mem_wb_mem_read_data, mem_wb_alu_result;
wire [4:0]  mem_wb_destination_reg;
// WB
wire [31:0] write_back_data;

///////////////////////////// Instruction Fetch    
    IF_pipe_stage if_stage (
        .clk(clk), .reset(reset),
        .en(Data_Hazard),
        .branch_address(branch_address),
        .jump_address(jump_address),
        .branch_taken(branch_taken),
        .jump(jump),
        .pc_plus4(pc_plus4),
        .instr(instr)
    );
        
///////////////////////////// IF/ID registers
    pipe_reg_en #(.WIDTH(42)) if_id_reg (
        .clk(clk), .reset(reset),
        .en(Data_Hazard),
        .flush(IF_Flush),
        .d({pc_plus4, instr}),
        .q({if_id_pc_plus4, if_id_instr})
    );

///////////////////////////// Instruction Decode 
    ID_pipe_stage id_stage (
        .clk(clk), .reset(reset),
        .pc_plus4(if_id_pc_plus4),
        .instr(if_id_instr),
        .mem_wb_reg_write(mem_wb_reg_write),
        .mem_wb_write_reg_addr(mem_wb_destination_reg),
        .mem_wb_write_back_data(write_back_data),
        .Data_Hazard(Data_Hazard),
        .Control_Hazard(IF_Flush),
        .reg1(reg1), .reg2(reg2),
        .imm_value(imm_value),
        .branch_address(branch_address),
        .jump_address(jump_address),
        .branch_taken(branch_taken),
        .destination_reg(destination_reg),
        .mem_to_reg(mem_to_reg),
        .alu_op(alu_op),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .alu_src(alu_src),
        .reg_write(reg_write),
        .jump(jump)
    );
             
///////////////////////////// ID/EX registers 
    pipe_reg #(.WIDTH(140)) id_ex_reg (
        .clk(clk), .reset(reset),
        .d({mem_to_reg, reg_write, mem_read, mem_write, alu_src, alu_op,
            reg1, reg2, imm_value, if_id_instr, destination_reg}),
        .q({id_ex_mem_to_reg, id_ex_reg_write, id_ex_mem_read, id_ex_mem_write, id_ex_alu_src, id_ex_alu_op,
            id_ex_reg1, id_ex_reg2, id_ex_imm_value, id_ex_instr, id_ex_destination_reg})
    );

///////////////////////////// Hazard_detection unit
    Hazard_detection hazard_unit (
        .id_ex_mem_read(id_ex_mem_read),
        .id_ex_destination_reg(id_ex_destination_reg),
        .if_id_rs(if_id_instr[25:21]),
        .if_id_rt(if_id_instr[20:16]),
        .branch_taken(branch_taken),
        .jump(jump),
        .Data_Hazard(Data_Hazard),
        .IF_Flush(IF_Flush)
    );
           
///////////////////////////// Execution    
    EX_pipe_stage ex_stage (
        .id_ex_instr(id_ex_instr),
        .reg1(id_ex_reg1), .reg2(id_ex_reg2),
        .id_ex_imm_value(id_ex_imm_value),
        .ex_mem_alu_result(ex_mem_alu_result),
        .mem_wb_write_back_result(write_back_data),
        .id_ex_alu_src(id_ex_alu_src),
        .id_ex_alu_op(id_ex_alu_op),
        .Forward_A(Forward_A), .Forward_B(Forward_B),
        .alu_in2_out(alu_in2_out),
        .alu_result(alu_result)
    );
        
///////////////////////////// Forwarding unit
    EX_Forwarding_unit fwd_unit (
        .ex_mem_reg_write(ex_mem_reg_write),
        .ex_mem_write_reg_addr(ex_mem_destination_reg),
        .id_ex_instr_rs(id_ex_instr[25:21]),
        .id_ex_instr_rt(id_ex_instr[20:16]),
        .mem_wb_reg_write(mem_wb_reg_write),
        .mem_wb_write_reg_addr(mem_wb_destination_reg),
        .Forward_A(Forward_A),
        .Forward_B(Forward_B)
    );
     
///////////////////////////// EX/MEM registers
    pipe_reg #(.WIDTH(73)) ex_mem_reg (
        .clk(clk), .reset(reset),
        .d({id_ex_mem_to_reg, id_ex_reg_write, id_ex_mem_read, id_ex_mem_write,
            alu_result, alu_in2_out, id_ex_destination_reg}),
        .q({ex_mem_mem_to_reg, ex_mem_reg_write, ex_mem_mem_read, ex_mem_mem_write,
            ex_mem_alu_result, ex_mem_alu_in2_out, ex_mem_destination_reg})
    );
    
///////////////////////////// memory    
    data_memory dmem (
        .clk(clk),
        .mem_access_addr(ex_mem_alu_result),
        .mem_write_data(ex_mem_alu_in2_out),
        .mem_write_en(ex_mem_mem_write),
        .mem_read_en(ex_mem_mem_read),
        .mem_read_data(mem_read_data)
    );

///////////////////////////// MEM/WB registers  
    pipe_reg #(.WIDTH(71)) mem_wb_reg (
        .clk(clk), .reset(reset),
        .d({ex_mem_mem_to_reg, ex_mem_reg_write, mem_read_data, ex_mem_alu_result, ex_mem_destination_reg}),
        .q({mem_wb_mem_to_reg, mem_wb_reg_write, mem_wb_mem_read_data, mem_wb_alu_result, mem_wb_destination_reg})
    );

///////////////////////////// writeback    
    mux2 #(.mux_width(32)) wb_mux (
        .a(mem_wb_alu_result),
        .b(mem_wb_mem_read_data),
        .sel(mem_wb_mem_to_reg),
        .y(write_back_data)
    );

    assign result = write_back_data;
    
endmodule
