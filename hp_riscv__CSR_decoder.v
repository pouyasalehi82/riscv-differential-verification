//Sadra no ecall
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
//-- Last update:		june 5, 2024
//--
//-----------------------------------------------------------------------------
//-- 
//-- module name:		hp_riscv__CSR_decoder
//-- inputs:			func7, func3
//-- outputs:			CSR_mode 
//--
//-- Desrciption:		This module implements the ALU decoder of Risc-V Single cycle version 
//--			
//-----------------------------------------------------------------------------
module hp_riscv__CSR_decoder(func7, func3, func12, CSR_mode, ret_mode);
    input[2:0] func3;
    input[6:0] func7;
    input [11:0] func12;
    output [1:0] CSR_mode;
    output [1:0] ret_mode;

    localparam[1:0] CSR_R_Type = 2'b00, CSR_I_Type = 2'b01, CSR_xRet = 2'b10;
    localparam[1:0] mRet = 2'b00, uRet = 2'b01, sRet = 2'b10;

    assign CSR_mode = (~|func3 & func12[4:0] == 5'b00010) ? CSR_xRet : (func3[2]) ? CSR_I_Type : CSR_R_Type;
    assign ret_mode = (func12[11:5] == 7'b0011000) ? mRet : 
                      (func12[11:5] == 7'b0001000) ? sRet :
                      uRet;
endmodule
*/
//Pouya
module hp_riscv__CSR_decoder(func7, func3, func12, CSR_mode, ret_mode);
    input[2:0] func3;
    input[6:0] func7;
    input [11:0] func12;
    output [1:0] CSR_mode;
    output [1:0] ret_mode;

    localparam[1:0] CSR_R_Type = 2'b00, CSR_I_Type = 2'b01, CSR_xRet = 2'b10;
    
    //changed for ecall
    localparam[1:0] mRet = 2'b00, uRet = 2'b01, sRet = 2'b10, eCall = 2'b11;

    //changed for ecall
    wire is_ret   = (~|func3 & (func12[4:0] == 5'b00010));
    wire is_ecall = (~|func3 & (func12 == 12'h000));

    //added
    assign CSR_mode = (is_ret | is_ecall) ? CSR_xRet : (func3[2]) ? CSR_I_Type : CSR_R_Type;
    
    //added for trap detector for ecall
    assign ret_mode = is_ecall ? eCall :
                      (func12[11:5] == 7'b0011000) ? mRet : 
                      (func12[11:5] == 7'b0001000) ? sRet :
                      uRet;
endmodule