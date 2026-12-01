//-----------------------------------------------------------------------------
//-- 
//-- Project:			HP_RISC-V (High-Performance RISC-V)
//-- 
//-- Implemented by:	Saeed Safari, Alireza Saghaeian, Mohammad Amin Alinejad, Sadra Ghavami
//-- 					High-Performance Embedded Architecture Lab. (HiPEAL), 
//--					ECE School, College of Engineering, 
//--					University of Tehran
//--	
//-- Last update:		june 5, 2024
//--
//-----------------------------------------------------------------------------
//-- 
//-- module name:		hp_riscv__ALU_decoder
//-- inputs:			func7, func3, ALU_OP
//-- outputs:			ALU_control, slt 
//--
//-- Desrciption:		This module implements the ALU decoder of Risc-V Single cycle version 
//--			
//-----------------------------------------------------------------------------

module hp_riscv__ALU_decoder (
    func7,
    func3,
    ALU_OP,
    ALU_control,
    slt,
    MD_op
);
  input [2:0] func3;
  input [6:0] func7;
  input [3:0] ALU_OP;
  output reg [3:0] ALU_control;
  output reg slt;
  output MD_op;

  localparam[3:0] ALU_op_U_auopc_type = 4'b0000, ALU_op_U_type = 4'b0001, ALU_op_J_type = 4'b0010,
                    ALU_op_B_type = 4'b0011, ALU_op_S_type = 4'b0100, ALU_op_L_type = 4'b0101, 
                    ALU_op_R_type = 4'b0110, ALU_op_I_type = 4'b0111, ALU_op_CSR_type = 4'b1000;

  localparam[3:0] ALU_control_add = 4'd0, ALU_control_sub = 4'd1, ALU_control_sll = 4'd2, 
                    ALU_control_srl = 4'd3, ALU_control_sra = 4'd4,
                    ALU_control_xor = 4'd5, ALU_control_and = 4'd6, ALU_control_or = 4'd7,
                     ALU_control_src2 = 4'd8, ALU_control_src1 = 4'd9;

  localparam[2:0] func3_add_sub = 3'b000, func3_sll = 3'b001, func3_slt = 3'b010, func3_sltu = 3'b011,
                    func3_xor = 3'b100, func3_srl_sra = 3'b101, func3_or = 3'b110, func3_and = 3'b111;

  localparam[2:0] func3_beq = 3'b000, func3_bne = 3'b001, func3_blt = 3'b100, func3_bge = 3'b101, func3_bltu = 3'b110, func3_bgeu = 3'b111;

  localparam [1:0] func3_csr_src1 = 2'b01, func3_csr_or = 2'b10, func3_csr_xor = 2'b11;

  reg r_type_inst;
  assign MD_op = (~|func7[6:1]) & func7[0] & r_type_inst;

  always @(*) begin

    ALU_control = ALU_control_add;
    slt = 1'b0;
    r_type_inst = 1'b0;

    case (ALU_OP)
      ALU_op_U_auopc_type: ALU_control = ALU_control_add;

      ALU_op_U_type: ALU_control = ALU_control_src2;

      ALU_op_J_type: ALU_control = ALU_control_add;

      ALU_op_B_type: ALU_control = ALU_control_sub;

      ALU_op_S_type: ALU_control = ALU_control_add;

      ALU_op_L_type: ALU_control = ALU_control_add;

      ALU_op_CSR_type:
      ALU_control = (func3[1:0] == func3_csr_src1) ? ALU_control_src1 :
                                           (func3[1:0] == func3_csr_or) ? ALU_control_or :
                                           (func3[1:0] == func3_csr_xor) ? ALU_control_xor : ALU_control_add;

      ALU_op_R_type: begin
        r_type_inst = 1'b1;
        {ALU_control, slt} = (func3 == func3_add_sub) ? {(func7[5] ? ALU_control_sub : ALU_control_add), 1'b0} :
                                                (func3 == func3_sll) ? {ALU_control_sll, 1'b0} :
                                                (func3 == func3_slt) ? {ALU_control_sub, 1'b1} :
                                                (func3 == func3_sltu) ? {ALU_control_sub, 1'b1} :
                                                (func3 == func3_xor) ? {ALU_control_xor, 1'b0} : 
                                                (func3 == func3_srl_sra) ? {(func7[5] ? ALU_control_sra : ALU_control_srl), 1'b0} :
                                                (func3 == func3_or) ? {ALU_control_or, 1'b0} :
                                                (func3 == func3_and) ? {ALU_control_and, 1'b0} : {ALU_control_add, 1'b0};
      end
      ALU_op_I_type:
      {ALU_control, slt} = (func3 == func3_add_sub) ? {ALU_control_add, 1'b0} :
                                                (func3 == func3_sll) ? {ALU_control_sll, 1'b0} :
                                                (func3 == func3_slt) ? {ALU_control_sub, 1'b1} :
                                                (func3 == func3_sltu) ? {ALU_control_sub, 1'b1} :
                                                (func3 == func3_xor) ? {ALU_control_xor, 1'b0} : 
                                                (func3 == func3_srl_sra) ? {(func7[5] ? ALU_control_sra : ALU_control_srl), 1'b0} :
                                                (func3 == func3_or) ? {ALU_control_or, 1'b0} :
                                                (func3 == func3_and) ? {ALU_control_and, 1'b0} : {ALU_control_add, 1'b0};
    endcase

  end


endmodule