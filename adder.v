//-----------------------------------------------------------------------------
//-- 
//-- Project:			HP_RISC-V (High-Performance RISC-V)
//-- 
//-- Implemented by:	Saeed Safari, Sadra Ghavami, Alireza Saghaeian, Mohammad Amin Alinejad
//-- 					High-Performance Embedded Architecture Lab. (HiPEAL), 
//--					ECE School, College of Engineering, 
//--					University of Tehran
//--	
//-- Last update:		Feb 27, 2024
//--
//-----------------------------------------------------------------------------
//-- 
//-- module name:		adder
//-- inputs:			in1, in2
//-- outputs:			out
//--
//-- Desrciption:		A simple adder with configurable width 
//--			
//-----------------------------------------------------------------------------

module adder #(parameter width = 32)(in1, in2, out);
    input[width-1:0] in1, in2;
    output[width-1:0] out;
    assign out = in1 + in2;
endmodule