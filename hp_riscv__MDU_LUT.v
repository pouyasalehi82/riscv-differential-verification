//Pouya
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
//-- Last update:		Sep 16, 2024
//--
//-----------------------------------------------------------------------------
//-- 
//-- module name:		hp_riscv__MDU_LUT
//-- inputs:			func3
//-- outputs:			A_sel, B_sel, res_sel
//--
//-- Desrciption:		This module implements the M extension's Multiply Division Unit's input/output selection
//--			
//-----------------------------------------------------------------------------
module hp_riscv__MDU_LUT(func3, A_sel, B_sel, res_sel);
    input [2:0] func3;
    output reg A_sel, B_sel, res_sel;
    localparam [2:0] mul = 3'b000, mulh = 3'b001, mulhsu = 3'b010, 
                     mulhu = 3'b011, div = 3'b100, divu = 3'b101, 
                     rem = 3'b110, remu = 3'b111;
    always @(func3) begin
        {A_sel, B_sel, res_sel} = 3'd0;
        case (func3)
            mul:    {A_sel, B_sel, res_sel} = 3'b000;
            mulh:   {A_sel, B_sel, res_sel} = 3'b001;
            mulhsu: {A_sel, B_sel, res_sel} = 3'b011;
            mulhu:  {A_sel, B_sel, res_sel} = 3'b111;
            div:    {A_sel, B_sel, res_sel} = 3'b000;
            divu:   {A_sel, B_sel, res_sel} = 3'b110;
            rem:    {A_sel, B_sel, res_sel} = 3'b001;
            remu:   {A_sel, B_sel, res_sel} = 3'b111;
        endcase
    end
endmodule

*/
module hp_riscv__MDU_LUT(func3, A_sel, B_sel, res_sel);
    input [2:0] func3;
    output reg A_sel, B_sel, res_sel;
    
    // M-Extension func3 values
    localparam [2:0] mul = 3'b000, mulh = 3'b001, mulhsu = 3'b010, 
                     mulhu = 3'b011, div = 3'b100, divu = 3'b101, 
                     rem = 3'b110, remu = 3'b111;
                     
    always @(*) begin
       
        {A_sel, B_sel, res_sel} = 3'b000;
        
        case (func3)
            mul:    {A_sel, B_sel, res_sel} = 3'b000; // A:Signed, B:Signed, Res:Lower 32
            mulh:   {A_sel, B_sel, res_sel} = 3'b001; // A:Signed, B:Signed, Res:Upper 32   //we fixed this
            mulhsu: {A_sel, B_sel, res_sel} = 3'b011; // A:Signed, B:Unsigned, Res:Upper 32
            mulhu:  {A_sel, B_sel, res_sel} = 3'b111; // A:Unsigned, B:Unsigned, Res:Upper 32
            
            div:    {A_sel, B_sel, res_sel} = 3'b000; // Res: Quotient  //added
            divu:   {A_sel, B_sel, res_sel} = 3'b110; // Res: Quotient
            rem:    {A_sel, B_sel, res_sel} = 3'b001; // Res: Remainder
            remu:   {A_sel, B_sel, res_sel} = 3'b111; // Res: Remainder
        endcase
    end
endmodule