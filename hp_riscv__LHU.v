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
//-- module name:		hp_riscv__LHU
//-- inputs:			res_in, load_mode
//-- outputs:			res_out
//--
//-- Desrciption:		Load Handler Unit for different load modes(B,UB, HW, UHW, etc)
//--			
//-----------------------------------------------------------------------------

module hp_riscv__LHU(res_in, load_mode, res_out);
    input [31:0] res_in;
    input [2:0] load_mode;
    output reg [31:0] res_out;
    
    localparam LB = 3'b000, LH = 3'b001, LW = 3'b010, LBU = 3'b100, LHU = 3'b101;
    always @(*) begin
        case (load_mode)
            LB:     res_out = {{24{res_in[7]}}, res_in[7:0]};
            LH:     res_out = {{16{res_in[15]}}, res_in[15:0]};
            LW:     res_out = res_in;
            LBU:    res_out = {24'b0, res_in[7:0]};
            LHU:    res_out = {16'b0, res_in[15:0]};    
            default: res_out = res_in;
        endcase
    end
endmodule