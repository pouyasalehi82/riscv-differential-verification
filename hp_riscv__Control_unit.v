//-----------------------------------------------------------------------------
//-- 
//-- Project:			HP_RISC-V (High-Performance RISC-V)
//-- 
//-- Implemented by:	Saeed Safari, Alireza Saghaeian, Mohammad Amin Alinejad, Sadra Ghavami
//-- 					High-Performance Embedded Architecture Lab. (HiPEAL), 
//--					ECE School, College of Engineering, 
//--					University of Tehran
//--	
//-- Last update:		Aug 18, 2024
//--
//-----------------------------------------------------------------------------
//-- 
//-- module name:		hp_riscv__Control_unit
//-- inputs:			Func7, Func3, Opcode, Zero, Neg
//-- outputs:			ALUControl, PcSrc, RegWrite, ImmSrc, ALUSrc, ALUOp, MemWrite, ResultSrc, SrcU, JalSrc   
//--
//-- Desrciption:		This module implements the control unit of Risc-V  pipelined version 
//--			
//-----------------------------------------------------------------------------

module hp_riscv__Control_unit (
    func3,
    func7,
    func12,
    OP,
    reg_write_ID,
    PC_update_ID,
    branch_ID,
    slt_ID,
    srcU_ID,
    mem_read_ID,
    mem_write_ID,
    JAL_src_ID,
    ALU_srcA_ID,
    ALU_srcB_ID,
    result_src_ID,
    imm_src_ID,
    ALU_control_ID,
    CSR_write_ID,
    CSR_sel_ID,
    ret_mode_ID,
    xret_ID,
    illegal_inst_ID,
    MD_op_ID,
    priv_mode
);

  input [6:0] func7, OP;
  input [2:0] func3;
  input [11:0] func12;
  input [1:0] priv_mode;

  output reg_write_ID, PC_update_ID, branch_ID, 
           slt_ID, srcU_ID, mem_read_ID, mem_write_ID, JAL_src_ID, 
           ALU_srcA_ID, CSR_write_ID, CSR_sel_ID, xret_ID, illegal_inst_ID, MD_op_ID;

  output [1:0] result_src_ID, ALU_srcB_ID, ret_mode_ID;
  output [2:0] imm_src_ID;
  output [3:0] ALU_control_ID;

  wire [3:0] ALU_OP;
  wire [1:0] CSR_mode;

  hp_riscv__main_decoder main_dcd (
      .OP(OP),
      .func3(func3),
      .branch(branch_ID),
      .PC_update(PC_update_ID),
      .reg_write(reg_write_ID),
      .imm_src(imm_src_ID),
      .ALU_srcB(ALU_srcB_ID),
      .ALU_srcA(ALU_srcA_ID),
      .ALU_OP(ALU_OP),
      .mem_read(mem_read_ID),
      .mem_write(mem_write_ID),
      .result_src(result_src_ID),
      .srcU(srcU_ID),
      .JAL_src(JAL_src_ID),
      .CSR_mode(CSR_mode),
      .CSR_write(CSR_write_ID),
      .CSR_sel(CSR_sel_ID),
      .ret_mode_ID(ret_mode_ID),
      .xret_ID(xret_ID),
      .illegal_inst_ID(illegal_inst_ID),
      .priv_mode(priv_mode)
  );



  hp_riscv__ALU_decoder ALU_dcd (
      .func7(func7),
      .func3(func3),
      .ALU_OP(ALU_OP),
      .ALU_control(ALU_control_ID),
      .slt(slt_ID),
      .MD_op(MD_op_ID)
  );

  hp_riscv__CSR_decoder CSR_dcd (
      .func7(func7),
      .func3(func3),
      .func12(func12),
      .CSR_mode(CSR_mode),
      .ret_mode(ret_mode_ID)
  );

endmodule
