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
//-- module name:		mux2to1
//-- inputs:			in1, in2, sel
//-- outputs:			out
//--
//-- Desrciption:		A simple mux with configurable width 
//--			
//-----------------------------------------------------------------------------

module mux2to1 #(parameter width = 32) (in1, in2, sel, out);
    input [width-1:0] in1, in2;
    input sel;
    output [width-1:0] out;
    assign out = sel ? in2 : in1;
endmodule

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
//-- module name:		mux3to1
//-- inputs:			in1, in2, in3, sel
//-- outputs:			out
//--
//-- Desrciption:		A simple mux with configurable width 
//--			
//-----------------------------------------------------------------------------

module mux3to1 #(parameter width = 32) (in1, in2, in3, sel, out);
    input [width-1:0] in1, in2, in3;
    input [1:0] sel;
    output [width-1:0] out;
    assign out = (sel == 2'b10) ? in3 :
                 (sel == 2'b01) ? in2 :
                  in1;
endmodule
