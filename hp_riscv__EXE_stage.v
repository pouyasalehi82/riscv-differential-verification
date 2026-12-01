//By Sadra
/*
//-----------------------------------------------------------------------------
//-- 
//-- Project:			HP_RISC-V (High-Performance RISC-V)
//-- 
//-- Implemented by:	Saeed Safari, Sadra Ghavami, Alireza Saghaeian, Mohammad Amin Alinejad
//-- 					High-Performance Embedded Architecture Lab. (HiPEAL), 
//--					ECE School, College of Engineering, 
//--					University of Tehran
//--	
//-- Last update:		Aug 18, 2024
//--
//-----------------------------------------------------------------------------
//-- 
//-- module name:		hp_riscv__EXE_stage
//-- inputs:			reg_write_EXE,  PC_update_EXE, branch_EXE, slt_EXE, 
//--                    mem_write_EXE, srcU_EXE, JAL_src_EXE, ALU_srcA_EXE, ALU_srcB_EXE,
//--                    result_src_EXE, forwardA_EXE, forwardB_EXE
//--                    func3_EXE, ALU_control_EXE,
//--                    instr_IF, PC_IF, RD1_EXE, RD2_EXE, result_WB, calc_result_MEM, PC_EXE, imm_ext_EXE
//-- outputs:			PC_src_EXE, calc_result_EXE, write_data_EXE, JALR_mux_out_EXE
//--
//-- Desrciption:		Pipelined RiscV Execution Stage
//--			
//-----------------------------------------------------------------------------
module hp_riscv__EXE_stage(clk, rst, reg_write_EXE, result_src_EXE, forwardA_EXE, 
                           forwardB_EXE, forward_CSR_EXE, PC_update_EXE, 
                           branch_EXE, slt_EXE, mem_write_EXE, srcU_EXE, 
                           JAL_src_EXE, ALU_srcA_EXE, ALU_srcB_EXE, CSR_write_WB, CSR_sel_EXE,
                           ALU_control_EXE, CSR_addr_EXE, CSR_addr_WB,
                           RD1_EXE, 
                           RD2_EXE, result_WB, calc_result_MEM, PC_EXE, 
                           imm_ext_EXE, CSR_write_data_MEM, CSR_write_data_WB, func3_EXE, PC_src_EXE, calc_result_EXE, 
                           write_data_EXE, JALR_mux_out_EXE, CSR_write_data_EXE,
                           priv_mode_EXE, CSR_trap_write_EXE, CSR_trap_data_EXE, CSR_write_sel_EXE, CSR_read_sel_EXE, CSR_read_data_EXE,
                           MD_op_EXE, MD_stall_EXE);

    input clk, rst, reg_write_EXE,  PC_update_EXE, branch_EXE, slt_EXE, mem_write_EXE, srcU_EXE, JAL_src_EXE, ALU_srcA_EXE,
          CSR_sel_EXE, CSR_write_WB, forward_CSR_EXE, CSR_trap_write_EXE,
          MD_op_EXE;
    input [1:0] result_src_EXE, forwardA_EXE, forwardB_EXE, ALU_srcB_EXE;
    input [2:0] func3_EXE;
    input [3:0] ALU_control_EXE, CSR_read_sel_EXE, CSR_write_sel_EXE;
    input [11:0] CSR_addr_EXE, CSR_addr_WB;
    input [31:0]  RD1_EXE, RD2_EXE, result_WB, calc_result_MEM, PC_EXE, 
                  imm_ext_EXE, CSR_write_data_MEM, CSR_write_data_WB, CSR_trap_data_EXE;
    output PC_src_EXE, MD_stall_EXE;
    output [1:0] priv_mode_EXE;
    output[31:0] calc_result_EXE, write_data_EXE, JALR_mux_out_EXE, CSR_write_data_EXE, CSR_read_data_EXE;

    wire slt_src_EXE, neg_EXE, zero_EXE, c_EXE, ov_EXE, cnd_check, CSR_write_en_EXE;
    
      wire div_by_zero_EXE, m_overflow_EXE;

    wire [3:0] CSR_read_addr_EXE, CSR_write_addr_EXE;
    wire [31:0] srcA_EXE, srcB_EXE, operation_result_EXE, slt_value_EXE, ALU_result_EXE,
                JAL_adder_out_EXE, jump_result_EXE, Forward_RD1_EXE, CSR_data_EXE, CSR_selected_data_EXE, MD_res_EXE;
 
    assign CSR_write_data_EXE = ALU_result_EXE; 
    assign CSR_write_en_EXE = CSR_trap_write_EXE | CSR_write_WB;
    // Muxes:
    assign Forward_RD1_EXE = (forwardA_EXE == 2'b10) ? calc_result_MEM : 
                              (forwardA_EXE == 2'b01) ? result_WB :
                              RD1_EXE;
    assign write_data_EXE = (forwardB_EXE == 2'b10) ? calc_result_MEM : 
                            (forwardB_EXE == 2'b01) ? result_WB :
                            RD2_EXE;
    assign srcA_EXE = (ALU_srcA_EXE) ? imm_ext_EXE : Forward_RD1_EXE;
    assign srcB_EXE = (ALU_srcB_EXE == 2'b01) ? imm_ext_EXE :
                      (ALU_srcB_EXE == 2'b10) ? CSR_data_EXE :
                        write_data_EXE;
    assign slt_value_EXE = (slt_src_EXE) ? 32'd1 : 32'd0;
    assign ALU_result_EXE = (slt_EXE) ? slt_value_EXE : operation_result_EXE;
    assign jump_result_EXE = (srcU_EXE) ? JAL_adder_out_EXE : 
                              MD_op_EXE ? MD_res_EXE        :
                              ALU_result_EXE;
    assign JALR_mux_out_EXE = (JAL_src_EXE) ? operation_result_EXE : JAL_adder_out_EXE;
    assign calc_result_EXE = (CSR_sel_EXE) ? CSR_data_EXE : jump_result_EXE;
    assign CSR_data_EXE = (forward_CSR_EXE) ? CSR_write_data_MEM : CSR_read_data_EXE;
    assign CSR_selected_data_EXE = (CSR_trap_write_EXE) ? CSR_trap_data_EXE : CSR_write_data_WB;

    // Jump Adder:
    assign JAL_adder_out_EXE = PC_EXE + imm_ext_EXE;

    // ALU:
    hp_riscv__ALU ALU(.srcA(srcA_EXE), .srcB(srcB_EXE), .ALU_control(ALU_control_EXE), 
                      .neg(neg_EXE), .zero(zero_EXE), .c(c_EXE), .ov(ov_EXE), .operation_result(operation_result_EXE));
    
    // Condition Checker:
    hp_riscv__condition_check condition_checker(.func3(func3_EXE), .branch(branch_EXE), .slt(slt_EXE), .n(neg_EXE),
                                                .z(zero_EXE), .ov(ov_EXE),.c(c_EXE), .cond_check(cnd_check));
    
    hp_riscv__CSR_Addr_Decoder CSR_Address_Decoder(.read_addr_in(CSR_addr_EXE), .write_addr_in(CSR_addr_WB),.read_sel(CSR_read_sel_EXE),
                                                   .write_sel(CSR_write_sel_EXE), .read_addr(CSR_read_addr_EXE), .write_addr(CSR_write_addr_EXE));
    hp_riscv__CSR CSR_Register_File(.clk(clk), .rst(rst), 
                                    .A1(CSR_read_addr_EXE), .A2(CSR_write_addr_EXE), 
                                    .WD2(CSR_selected_data_EXE), .write(CSR_write_en_EXE), .priv_mode(priv_mode_EXE), 
                                    .RD1(CSR_read_data_EXE));
    
    // M Extension:
    hp_riscv__MDU Mult_Div_Unit(.clk(clk), .rst(rst), .srcA(srcA_EXE), .srcB(srcB_EXE), 
                                .func3(func3_EXE), .start(MD_op_EXE), .res_out(MD_res_EXE), .stall(MD_stall_EXE),
                                .div_by_zero(div_by_zero_EXE),.overflow(m_overflow_EXE));
    // PC_src Generator:
    assign PC_src_EXE = (branch_EXE & cnd_check) | PC_update_EXE;

    // slt_src Generator:
    assign slt_src_EXE = cnd_check & slt_EXE;
endmodule

*/

//Pouya Code

module hp_riscv__EXE_stage(clk, rst, reg_write_EXE, result_src_EXE, forwardA_EXE, 
                           forwardB_EXE, forward_CSR_EXE, PC_update_EXE, 
                           branch_EXE, slt_EXE, mem_write_EXE, srcU_EXE, 
                           JAL_src_EXE, ALU_srcA_EXE, ALU_srcB_EXE, CSR_write_WB, CSR_sel_EXE,
                           ALU_control_EXE, CSR_addr_EXE, CSR_addr_WB,
                           RD1_EXE, 
                           RD2_EXE, result_WB, calc_result_MEM, PC_EXE, 
                           imm_ext_EXE, CSR_write_data_MEM, CSR_write_data_WB, func3_EXE, PC_src_EXE, calc_result_EXE, 
                           write_data_EXE, JALR_mux_out_EXE, CSR_write_data_EXE,
                           priv_mode_EXE, CSR_trap_write_EXE, CSR_trap_data_EXE, CSR_write_sel_EXE, CSR_read_sel_EXE, CSR_read_data_EXE,
                           MD_op_EXE, MD_stall_EXE,
                           rs1_EXE); //we added that

    input clk, rst, reg_write_EXE,  PC_update_EXE, branch_EXE, slt_EXE, mem_write_EXE, srcU_EXE, JAL_src_EXE, ALU_srcA_EXE,
          CSR_sel_EXE, CSR_write_WB, forward_CSR_EXE, CSR_trap_write_EXE,
          MD_op_EXE;
    input [1:0] result_src_EXE, forwardA_EXE, forwardB_EXE, ALU_srcB_EXE;
    input [2:0] func3_EXE;
    input [3:0] ALU_control_EXE, CSR_read_sel_EXE, CSR_write_sel_EXE;
    input [11:0] CSR_addr_EXE, CSR_addr_WB;
    input [31:0]  RD1_EXE, RD2_EXE, result_WB, calc_result_MEM, PC_EXE, 
                  imm_ext_EXE, CSR_write_data_MEM, CSR_write_data_WB, CSR_trap_data_EXE;
    input [4:0] rs1_EXE; //added for one of the instructions

    output PC_src_EXE, MD_stall_EXE;
    output [1:0] priv_mode_EXE;
    output[31:0] calc_result_EXE, write_data_EXE, JALR_mux_out_EXE, CSR_write_data_EXE, CSR_read_data_EXE;

    wire slt_src_EXE, neg_EXE, zero_EXE, c_EXE, ov_EXE, cnd_check, CSR_write_en_EXE;
    
    wire div_by_zero_EXE, m_overflow_EXE;

    wire [3:0] CSR_read_addr_EXE, CSR_write_addr_EXE;
    wire [31:0] srcA_EXE, srcB_EXE, operation_result_EXE, slt_value_EXE, ALU_result_EXE,
                JAL_adder_out_EXE, jump_result_EXE, Forward_RD1_EXE, CSR_data_EXE, CSR_selected_data_EXE, MD_res_EXE;
 
    assign CSR_write_en_EXE = CSR_trap_write_EXE | CSR_write_WB;
    
    // Muxes:
    assign Forward_RD1_EXE = (forwardA_EXE == 2'b10) ? calc_result_MEM : 
                              (forwardA_EXE == 2'b01) ? result_WB :
                              RD1_EXE;
    assign write_data_EXE = (forwardB_EXE == 2'b10) ? calc_result_MEM : 
                            (forwardB_EXE == 2'b01) ? result_WB :
                            RD2_EXE;
    assign srcA_EXE = (ALU_srcA_EXE) ? imm_ext_EXE : Forward_RD1_EXE;
    assign srcB_EXE = (ALU_srcB_EXE == 2'b01) ? imm_ext_EXE :
                      (ALU_srcB_EXE == 2'b10) ? CSR_data_EXE :
                        write_data_EXE;
    assign slt_value_EXE = (slt_src_EXE) ? 32'd1 : 32'd0;
    assign ALU_result_EXE = (slt_EXE) ? slt_value_EXE : operation_result_EXE;
    assign jump_result_EXE = (srcU_EXE) ? JAL_adder_out_EXE : 
                              MD_op_EXE ? MD_res_EXE        :
                              ALU_result_EXE;
    assign JALR_mux_out_EXE = (JAL_src_EXE) ? operation_result_EXE : JAL_adder_out_EXE;
    assign calc_result_EXE = (CSR_sel_EXE) ? CSR_data_EXE : jump_result_EXE;
    assign CSR_data_EXE = (forward_CSR_EXE) ? CSR_write_data_MEM : CSR_read_data_EXE;
    assign CSR_selected_data_EXE = (CSR_trap_write_EXE) ? CSR_trap_data_EXE : CSR_write_data_WB;


    //changed for new csrr commands
    wire [31:0] csr_operand = (func3_EXE[2]) ? {27'd0, rs1_EXE} : Forward_RD1_EXE;
        
    
    wire [31:0] csr_new_data = (func3_EXE[1:0] == 2'b01) ? csr_operand :                       // csrrw, csrrwi
                               (func3_EXE[1:0] == 2'b10) ? (CSR_data_EXE | csr_operand) :      // csrrs, csrrsi
                               (func3_EXE[1:0] == 2'b11) ? (CSR_data_EXE & ~csr_operand) :     // csrrc, csrrci
                               csr_operand;

    assign CSR_write_data_EXE = csr_new_data;
    // ----------------------------------------------------------


    // Jump Adder:
    assign JAL_adder_out_EXE = PC_EXE + imm_ext_EXE;

    // ALU:
    hp_riscv__ALU ALU(.srcA(srcA_EXE), .srcB(srcB_EXE), .ALU_control(ALU_control_EXE), 
                      .neg(neg_EXE), .zero(zero_EXE), .c(c_EXE), .ov(ov_EXE), .operation_result(operation_result_EXE));
    
    // Condition Checker:
    hp_riscv__condition_check condition_checker(.func3(func3_EXE), .branch(branch_EXE), .slt(slt_EXE), .n(neg_EXE),
                                                .z(zero_EXE), .ov(ov_EXE),.c(c_EXE), .cond_check(cnd_check));
    
    hp_riscv__CSR_Addr_Decoder CSR_Address_Decoder(.read_addr_in(CSR_addr_EXE), .write_addr_in(CSR_addr_WB),.read_sel(CSR_read_sel_EXE),
                                                   .write_sel(CSR_write_sel_EXE), .read_addr(CSR_read_addr_EXE), .write_addr(CSR_write_addr_EXE));
    hp_riscv__CSR CSR_Register_File(.clk(clk), .rst(rst), 
                                    .A1(CSR_read_addr_EXE), .A2(CSR_write_addr_EXE), 
                                    .WD2(CSR_selected_data_EXE), .write(CSR_write_en_EXE), .priv_mode(priv_mode_EXE), 
                                    .RD1(CSR_read_data_EXE));
    
    // M Extension:
    hp_riscv__MDU Mult_Div_Unit(.clk(clk), .rst(rst), .srcA(srcA_EXE), .srcB(srcB_EXE), 
                                .func3(func3_EXE), .start(MD_op_EXE), .res_out(MD_res_EXE), .stall(MD_stall_EXE),
                                .div_by_zero(div_by_zero_EXE),.overflow(m_overflow_EXE));
    // PC_src Generator:
    assign PC_src_EXE = (branch_EXE & cnd_check) | PC_update_EXE;

    // slt_src Generator:
    assign slt_src_EXE = cnd_check & slt_EXE;
endmodule