//-----------------------------------------------------------------------------
//-- 
//-- Project:			HP_RISC-V (High-Performance RISC-V)
//-- 
//-- Implemented by:	Saeed Safari, 
//-- 					High-Performance Embedded Architecture Lab. (HiPEAL), 
//--					ECE School, College of Engineering, 
//--					University of Tehran
//--	
//-- Last update:		May 14, 2023
//--
//-----------------------------------------------------------------------------
//-- 
//-- module name:		counter
//-- inputs:			clk, rst, clr, cen, 
//-- outputs:			at_max
//--
//-- Desrciption:		a simple counter
//--			
//-----------------------------------------------------------------------------

module counter #(parameter MAX = 32,
                 parameter WIDTH = $clog2(MAX) + 1) (clk, rst, clr, cen, at_max);
    input clk, rst, clr, cen;
    output at_max;
    reg [WIDTH-1:0] count;
    always @(posedge clk) begin
        if(rst)
            count = {(WIDTH){1'b0}};
        else if (clr)
            count = {(WIDTH){1'b0}};
        else if (cen)
            count = count + 1;
    end
    assign at_max = (count == MAX) ? 1'b1 : 1'b0;
endmodule