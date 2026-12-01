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
//-- module name:		ID_stage
//-- inputs:			clk, rst, JALR_mux_out_EXE, stall_IF, PC_src_EXE
//-- outputs:			instr_IF, PC_IF
//--
//-- Desrciption:		Pipelined RiscV Instruction Decode Stage
//--			
//-----------------------------------------------------------------------------

module hp_riscv__ID_stage (clk, rst, instr_ID, reg_write_WB, 
                           result_WB, reg_write_ID, PC_update_ID,
                           branch_ID, slt_ID, srcU_ID,
                           mem_write_ID, JAL_src_ID, ALU_srcA_ID, ALU_srcB_ID,
                           CSR_write_ID, CSR_sel_ID,
                           result_src_ID, CSR_addr_ID, RD1_ID, RD2_ID,
                           imm_ext_ID, func3_ID, ALU_control_ID,
                           rs1_ID, rs2_ID, rd_ID, rd_WB, 
                           mem_read_ID, priv_mode, ret_mode_ID, xret_ID, illegal_instr_ID, MD_op_ID);
    input clk, rst, reg_write_WB;
    input [31:0] instr_ID, result_WB;
    input [4:0] rd_WB;
    input [1:0] priv_mode;

    output reg_write_ID, PC_update_ID,
           branch_ID, slt_ID, srcU_ID, mem_read_ID,
           mem_write_ID, JAL_src_ID, ALU_srcA_ID, CSR_write_ID, CSR_sel_ID,
           xret_ID, illegal_instr_ID, MD_op_ID;
    output [1:0] result_src_ID, ALU_srcB_ID, ret_mode_ID;
    output [2:0] func3_ID;
    output [3:0] ALU_control_ID;
    output [4:0] rs1_ID, rs2_ID, rd_ID;
    output [11:0] CSR_addr_ID;
    output [31:0] RD1_ID, RD2_ID, imm_ext_ID;

    wire [2:0] imm_src_ID;
    wire [6:0] OP_ID, func7_ID;
    wire [11:0] func12_ID;

    // Assignments:
    assign func3_ID = instr_ID[14:12];
    assign func7_ID = instr_ID[31:25];
    assign func12_ID = instr_ID[31:20];
    assign OP_ID = instr_ID[6:0];
    assign rs1_ID = instr_ID[19:15];
    assign rs2_ID = instr_ID[24:20];
    assign rd_ID = instr_ID[11:7];
    assign CSR_addr_ID = instr_ID[31:20];

    // Modules:
    hp_riscv__Control_unit controler(.func3(func3_ID), .func7(func7_ID), .OP(OP_ID), .reg_write_ID(reg_write_ID),
                                     .PC_update_ID(PC_update_ID), .branch_ID(branch_ID), .slt_ID(slt_ID), 
                                     .srcU_ID(srcU_ID), .mem_read_ID(mem_read_ID), .mem_write_ID(mem_write_ID), .JAL_src_ID(JAL_src_ID),
                                     .ALU_srcB_ID(ALU_srcB_ID), .result_src_ID(result_src_ID), .imm_src_ID(imm_src_ID),
                                     .func12(func12_ID), .ALU_srcA_ID(ALU_srcA_ID),
                                     .ALU_control_ID(ALU_control_ID), .CSR_write_ID(CSR_write_ID), .CSR_sel_ID(CSR_sel_ID),
                                     .priv_mode(priv_mode), .xret_ID(xret_ID), .illegal_inst_ID(illegal_instr_ID), .ret_mode_ID(ret_mode_ID), .MD_op_ID(MD_op_ID));
    
    
    hp_riscv__negedge_register_file register_file (.clk(clk), .rst(rst), .WE3(reg_write_WB), 
                                           .A1(rs1_ID), .A2(rs2_ID), .A3(rd_WB), .WD3(result_WB), 
                                           .RD1(RD1_ID), .RD2(RD2_ID));

    hp_riscv__extender imm_extender (.inst(instr_ID[31:7]), .imm_src(imm_src_ID), .imm(imm_ext_ID));
endmodule