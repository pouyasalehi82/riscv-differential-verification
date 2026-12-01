//Sadra without ecall
/*
//-----------------------------------------------------------------------------
//-- 
//-- Project:			HP_RISC-V (High-Performance RISC-V)
//-- 
//-- Implemented by:	Saeed Safari, Alireza Saghaeian, Mohammad Amin Alinejad, Sadra Ghavami
//-- 					High-Performance Embedded Architecture Lab. (HiPEAL), 
//--					ECE School, College of Engineering, 
//--					University of Tehran
//--	
//-- Last update:		Feb 27, 2024
//--
//-----------------------------------------------------------------------------
//-- 
//-- module name:		hp_riscv__main_decoder
//-- inputs:			OP, func3
//-- outputs:			branch, Jump, reg_write, imm_src, ALU_src, ALU_OP, mem_write, result_src, srcU, JAL_src, LoadMode, mem_writeMode  
//--
//-- Desrciption:		This module implements the main decoder of Risc-V Single cycle version 
//--			
//-----------------------------------------------------------------------------
module hp_riscv__main_decoder(OP, func3, CSR_mode, ret_mode_ID,
                              branch, PC_update, reg_write, imm_src, 
                              ALU_srcB, ALU_srcA, ALU_OP, mem_read, mem_write, result_src, 
                              srcU, JAL_src, CSR_write, CSR_sel, xret_ID, illegal_inst_ID, priv_mode);
    
    input[6:0] OP;
    input[2:0] func3;
    input[1:0] CSR_mode, ret_mode_ID;
    input[1:0] priv_mode;

    output reg branch, PC_update, reg_write, ALU_srcA, mem_read, mem_write, srcU, JAL_src, 
               CSR_write, CSR_sel, xret_ID;
    output illegal_inst_ID;
    output reg [1:0] result_src, ALU_srcB;
    output reg [2:0] imm_src;
    output reg [3:0] ALU_OP; 

    localparam[6:0] Lui = 7'b0110111, Auipc = 7'b0010111, Jal = 7'b1101111, Jalr = 7'b1100111, B_type = 7'b1100011,
                    L_type = 7'b0000011, S_type = 7'b0100011, I_type = 7'b0010011, R_type = 7'b0110011, CSR_type = 7'b1110011, 
                    NOP = 7'b0000000;
    
    localparam[2:0] imm_src_I_type = 3'b000, imm_src_U_type = 3'b001, imm_src_J_type = 3'b010, 
                    imm_src_B_type = 3'b011, imm_src_S_type = 3'b100, imm_src_I_Sh_type = 3'b110,
                    imm_src_I_CSR_Type = 3'b111;
    
    localparam[1:0] CSR_R_Type = 2'b00, CSR_I_Type = 2'b01, CSR_xRet = 2'b10;

    localparam[1:0] mRet = 2'b00, uRet = 2'b01, sRet = 2'b10;

    localparam MACHINE = 2'b11, SUPERVISOR = 2'b01, USER = 2'b00;

    localparam[2:0] EXP_MODE = 3'b000, MRET_MODE = 3'b001, MPP_MODE = 3'b010;


//     localparam[2:0] ALU_OP_NOP = 3'b000, ALU_OP_U_type = 3'b001, ALU_OP_J_type = 3'b010, ALU_OP_B_type = 3'b011, ALU_OP_S_type = 3'b100, ALU_OP_L_type = 3'b101, ALU_OP_R_type = 3'b110, ALU_OP_I_type = 3'b111;

    localparam[3:0] ALU_op_U_auopc_type = 4'b0000, ALU_op_U_type = 4'b0001, ALU_op_J_type = 4'b0010,
                    ALU_op_B_type = 4'b0011, ALU_op_S_type = 4'b0100, ALU_op_L_type = 4'b0101, 
                    ALU_op_R_type = 4'b0110, ALU_op_I_type = 4'b0111, ALU_op_CSR_type = 4'b1000;
    
    
    localparam[2:0] func3_add_sub = 3'b000, func3_sll = 3'b001, func3_slt = 3'b010, func3_sltu = 3'b011,
                    func3_xor = 3'b100, func3_srl_sra = 3'b101, func3_or = 3'b110, func3_and = 3'b111;

    reg invalid_inst, priv_fault;
    always @(*) begin
        {branch, PC_update, reg_write, imm_src, ALU_srcB, ALU_srcA, ALU_OP, mem_read, mem_write, result_src, srcU, JAL_src, CSR_write, CSR_sel, xret_ID, invalid_inst} = 0;
        case(OP)
            R_type: {reg_write, imm_src, ALU_srcB, ALU_srcA, ALU_OP, mem_write, result_src, branch, srcU, JAL_src, PC_update, CSR_write, CSR_sel, mem_read, xret_ID} =
                    {1'b1, 3'b0, 2'b00, 1'b0, ALU_op_R_type, 1'b0, 2'b00, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};
            
            I_type: {reg_write, imm_src, ALU_srcB, ALU_srcA, ALU_OP, mem_write, result_src, branch, srcU, JAL_src, PC_update, CSR_write, CSR_sel, mem_read, xret_ID} =
                    {1'b1, ((func3 == func3_sll)||(func3 == func3_srl_sra)) ? imm_src_I_Sh_type : imm_src_I_type, 2'b01, 1'b0, ALU_op_I_type, 1'b0, 2'b00, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};

            Lui: {reg_write, imm_src, ALU_srcB, ALU_srcA, ALU_OP, mem_write, result_src, branch, srcU, JAL_src, PC_update, CSR_write, CSR_sel, mem_read, xret_ID} =
                 {1'b1, imm_src_U_type, 2'b01, 1'b0, ALU_op_U_type, 1'b0, 2'b00, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};

            Auipc: {reg_write, imm_src, ALU_srcB, ALU_srcA, ALU_OP, mem_write, result_src, branch, srcU, JAL_src, PC_update, CSR_write, CSR_sel, mem_read, xret_ID} =
                   {1'b1, imm_src_U_type, 2'b01, 1'b0, ALU_op_U_type, 1'b0, 2'b00, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};

            B_type: {reg_write, imm_src, ALU_srcB, ALU_srcA, ALU_OP, mem_write, result_src, branch, srcU, JAL_src, PC_update, CSR_write, CSR_sel, mem_read, xret_ID} =
                    {1'b0, imm_src_B_type, 2'b00, 1'b0, ALU_op_B_type, 1'b0, 2'b00, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};

            Jal: {reg_write, imm_src, ALU_srcB, ALU_srcA, ALU_OP, mem_write, result_src, branch, srcU, JAL_src, PC_update, CSR_write, CSR_sel, mem_read, xret_ID} =
                 {1'b1, imm_src_J_type, 2'b01, 1'b0, ALU_op_R_type, 1'b0, 2'b10, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0};
            
            Jalr: {reg_write, imm_src, ALU_srcB, ALU_srcA, ALU_OP, mem_write, result_src, branch, srcU, JAL_src, PC_update, CSR_write, CSR_sel, mem_read, xret_ID} =
                  {1'b1, imm_src_I_type, 2'b01, 1'b0, ALU_op_J_type, 1'b0, 2'b10, 1'b0, 1'b0, 1'b1, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0};
            
            S_type: {reg_write, imm_src, ALU_srcB, ALU_srcA, ALU_OP, mem_write, result_src, branch, srcU, JAL_src, PC_update, CSR_write, CSR_sel, mem_read, xret_ID} =
                    {1'b0, imm_src_S_type, 2'b01, 1'b0, ALU_op_S_type, 1'b1, 2'b00, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};
            
            L_type: {reg_write, imm_src, ALU_srcB, ALU_srcA, ALU_OP, mem_write, result_src, branch, srcU, JAL_src, PC_update, CSR_write, CSR_sel, mem_read, xret_ID} =
                    {1'b1, imm_src_I_type, 2'b01, 1'b0, ALU_op_L_type, 1'b0, 2'b01, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0};
            
            CSR_type:{reg_write, imm_src, ALU_srcB, ALU_srcA, ALU_OP, mem_write, result_src, branch, srcU, JAL_src, PC_update, CSR_write, CSR_sel, mem_read, xret_ID} =
                    {1'b1, imm_src_I_CSR_Type, 2'b10, (CSR_mode == CSR_I_Type) ? 1'b1 : 1'b0, ALU_op_CSR_type, 1'b0, 2'b00, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b1, 1'b0, (CSR_mode == CSR_xRet) ? 1'b1 : 1'b0};

            NOP: {branch, PC_update, reg_write, imm_src, ALU_srcB, ALU_srcA, ALU_OP, mem_read, mem_write, result_src, srcU, JAL_src, CSR_write, CSR_sel, xret_ID, invalid_inst} = 0;

            default: invalid_inst = 1'b1;
        endcase
    end

   always @(priv_mode, xret_ID, ret_mode_ID) begin
        priv_fault = 1'b0;
        if(xret_ID) begin
                if(ret_mode_ID == mRet && priv_mode == USER)
                        priv_fault = 1'b1;
        end
                
   end

   assign illegal_inst_ID = priv_fault | invalid_inst;
endmodule
*/


//Pouya for ecall
module hp_riscv__main_decoder(OP, func3, CSR_mode, ret_mode_ID,
                              branch, PC_update, reg_write, imm_src, 
                              ALU_srcB, ALU_srcA, ALU_OP, mem_read, mem_write, result_src, 
                              srcU, JAL_src, CSR_write, CSR_sel, xret_ID, illegal_inst_ID, priv_mode);
    
    input[6:0] OP;
    input[2:0] func3;
    input[1:0] CSR_mode, ret_mode_ID;
    input[1:0] priv_mode;

    output reg branch, PC_update, reg_write, ALU_srcA, mem_read, mem_write, srcU, JAL_src, 
               CSR_write, CSR_sel, xret_ID;
    output illegal_inst_ID;
    output reg [1:0] result_src, ALU_srcB;
    output reg [2:0] imm_src;
    output reg [3:0] ALU_OP; 

    localparam[6:0] Lui = 7'b0110111, Auipc = 7'b0010111, Jal = 7'b1101111, Jalr = 7'b1100111, B_type = 7'b1100011,
                    L_type = 7'b0000011, S_type = 7'b0100011, I_type = 7'b0010011, R_type = 7'b0110011, CSR_type = 7'b1110011, 
                    NOP = 7'b0000000;
    
    localparam[2:0] imm_src_I_type = 3'b000, imm_src_U_type = 3'b001, imm_src_J_type = 3'b010, 
                    imm_src_B_type = 3'b011, imm_src_S_type = 3'b100, imm_src_I_Sh_type = 3'b110,
                    imm_src_I_CSR_Type = 3'b111;
    
    localparam[1:0] CSR_R_Type = 2'b00, CSR_I_Type = 2'b01, CSR_xRet = 2'b10;

    localparam[1:0] mRet = 2'b00, uRet = 2'b01, sRet = 2'b10;

    localparam MACHINE = 2'b11, SUPERVISOR = 2'b01, USER = 2'b00;

    localparam[2:0] EXP_MODE = 3'b000, MRET_MODE = 3'b001, MPP_MODE = 3'b010;


//     localparam[2:0] ALU_OP_NOP = 3'b000, ALU_OP_U_type = 3'b001, ALU_OP_J_type = 3'b010, ALU_OP_B_type = 3'b011, ALU_OP_S_type = 3'b100, ALU_OP_L_type = 3'b101, ALU_OP_R_type = 3'b110, ALU_OP_I_type = 3'b111;

    localparam[3:0] ALU_op_U_auopc_type = 4'b0000, ALU_op_U_type = 4'b0001, ALU_op_J_type = 4'b0010,
                    ALU_op_B_type = 4'b0011, ALU_op_S_type = 4'b0100, ALU_op_L_type = 4'b0101, 
                    ALU_op_R_type = 4'b0110, ALU_op_I_type = 4'b0111, ALU_op_CSR_type = 4'b1000;
    
    
    localparam[2:0] func3_add_sub = 3'b000, func3_sll = 3'b001, func3_slt = 3'b010, func3_sltu = 3'b011,
                    func3_xor = 3'b100, func3_srl_sra = 3'b101, func3_or = 3'b110, func3_and = 3'b111;

    reg invalid_inst, priv_fault;
    always @(*) begin
        {branch, PC_update, reg_write, imm_src, ALU_srcB, ALU_srcA, ALU_OP, mem_read, mem_write, result_src, srcU, JAL_src, CSR_write, CSR_sel, xret_ID, invalid_inst} = 0;
        case(OP)
            R_type: {reg_write, imm_src, ALU_srcB, ALU_srcA, ALU_OP, mem_write, result_src, branch, srcU, JAL_src, PC_update, CSR_write, CSR_sel, mem_read, xret_ID} =
                    {1'b1, 3'b0, 2'b00, 1'b0, ALU_op_R_type, 1'b0, 2'b00, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};
            
            I_type: {reg_write, imm_src, ALU_srcB, ALU_srcA, ALU_OP, mem_write, result_src, branch, srcU, JAL_src, PC_update, CSR_write, CSR_sel, mem_read, xret_ID} =
                    {1'b1, ((func3 == func3_sll)||(func3 == func3_srl_sra)) ? imm_src_I_Sh_type : imm_src_I_type, 2'b01, 1'b0, ALU_op_I_type, 1'b0, 2'b00, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};

            Lui: {reg_write, imm_src, ALU_srcB, ALU_srcA, ALU_OP, mem_write, result_src, branch, srcU, JAL_src, PC_update, CSR_write, CSR_sel, mem_read, xret_ID} =
                 {1'b1, imm_src_U_type, 2'b01, 1'b0, ALU_op_U_type, 1'b0, 2'b00, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};

            Auipc: {reg_write, imm_src, ALU_srcB, ALU_srcA, ALU_OP, mem_write, result_src, branch, srcU, JAL_src, PC_update, CSR_write, CSR_sel, mem_read, xret_ID} =
                   {1'b1, imm_src_U_type, 2'b01, 1'b0, ALU_op_U_type, 1'b0, 2'b00, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};

            B_type: {reg_write, imm_src, ALU_srcB, ALU_srcA, ALU_OP, mem_write, result_src, branch, srcU, JAL_src, PC_update, CSR_write, CSR_sel, mem_read, xret_ID} =
                    {1'b0, imm_src_B_type, 2'b00, 1'b0, ALU_op_B_type, 1'b0, 2'b00, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};

            Jal: {reg_write, imm_src, ALU_srcB, ALU_srcA, ALU_OP, mem_write, result_src, branch, srcU, JAL_src, PC_update, CSR_write, CSR_sel, mem_read, xret_ID} =
                 {1'b1, imm_src_J_type, 2'b01, 1'b0, ALU_op_R_type, 1'b0, 2'b10, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0};
            
            Jalr: {reg_write, imm_src, ALU_srcB, ALU_srcA, ALU_OP, mem_write, result_src, branch, srcU, JAL_src, PC_update, CSR_write, CSR_sel, mem_read, xret_ID} =
                  {1'b1, imm_src_I_type, 2'b01, 1'b0, ALU_op_J_type, 1'b0, 2'b10, 1'b0, 1'b0, 1'b1, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0};
            
            S_type: {reg_write, imm_src, ALU_srcB, ALU_srcA, ALU_OP, mem_write, result_src, branch, srcU, JAL_src, PC_update, CSR_write, CSR_sel, mem_read, xret_ID} =
                    {1'b0, imm_src_S_type, 2'b01, 1'b0, ALU_op_S_type, 1'b1, 2'b00, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};
            
            L_type: {reg_write, imm_src, ALU_srcB, ALU_srcA, ALU_OP, mem_write, result_src, branch, srcU, JAL_src, PC_update, CSR_write, CSR_sel, mem_read, xret_ID} =
                    {1'b1, imm_src_I_type, 2'b01, 1'b0, ALU_op_L_type, 1'b0, 2'b01, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0};
            
           // CSR_type:{reg_write, imm_src, ALU_srcB, ALU_srcA, ALU_OP, mem_write, result_src, branch, srcU, JAL_src, PC_update, CSR_write, CSR_sel, mem_read, xret_ID} =
             //       {1'b1, imm_src_I_CSR_Type, 2'b10, (CSR_mode == CSR_I_Type) ? 1'b1 : 1'b0, ALU_op_CSR_type, 1'b0, 2'b00, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b1, 1'b0, (CSR_mode == CSR_xRet) ? 1'b1 : 1'b0};

           //Added 
           CSR_type:{reg_write, imm_src, ALU_srcB, ALU_srcA, ALU_OP, mem_write, result_src, branch, srcU, JAL_src, PC_update, CSR_write, CSR_sel, mem_read, xret_ID} =
                    {(func3 != 3'b000), imm_src_I_CSR_Type, 2'b10, (CSR_mode == CSR_I_Type) ? 1'b1 : 1'b0, ALU_op_CSR_type, 1'b0, 2'b00, 1'b0, 1'b0, 1'b0, 1'b0, (func3 != 3'b000), 1'b1, 1'b0, (CSR_mode == CSR_xRet) ? 1'b1 : 1'b0};

            NOP: {branch, PC_update, reg_write, imm_src, ALU_srcB, ALU_srcA, ALU_OP, mem_read, mem_write, result_src, srcU, JAL_src, CSR_write, CSR_sel, xret_ID, invalid_inst} = 0;

            default: invalid_inst = 1'b1;
        endcase
    end

   always @(priv_mode, xret_ID, ret_mode_ID) begin
        priv_fault = 1'b0;
        if(xret_ID) begin
                if(ret_mode_ID == mRet && priv_mode == USER)
                        priv_fault = 1'b1;
        end
                
   end

   assign illegal_inst_ID = priv_fault | invalid_inst;
endmodule