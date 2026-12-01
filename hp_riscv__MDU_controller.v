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
//-- module name:		hp_riscv__MDU_controller
//-- inputs:			clk, rst, start, div_by_zero, mult_done, div_done, mode
//-- outputs:			clr_dp, stall, start_div, mult_cen
//--
//-- Desrciption:		This module implements the controller of M extension's Multiply Division Unit
//--			
//-----------------------------------------------------------------------------


/*
module hp_riscv__MDU_controller(clk, rst, start, div_by_zero, mult_done, div_done, mode,
                                clr_dp, stall, start_div, mult_cen);
    input clk, rst, start, div_by_zero, mult_done, div_done, mode;
    output reg clr_dp, stall, start_div, mult_cen;

    reg [2:0] ps, ns;
    localparam [2:0] S0_idle = 3'd0, S1_multiply = 3'd1, 
                     S2_start_div = 3'd2, S3_wait_for_division = 3'd3, S4_done = 3'd4;
    always @(posedge clk) begin
        if(rst)
            ps = S0_idle;
        else
            ps = ns;
    end 

    always @(ps, start, div_done) begin
        {clr_dp, stall, start_div, mult_cen} = 4'd0;
        case (ps)
            S0_idle:                {clr_dp, stall} = {1'b1, start};
            S1_multiply:            {mult_cen, stall} = 2'b11;
            S2_start_div:           {stall, start_div} = 2'b11;
            S3_wait_for_division:   stall = ~div_done;
        endcase
    end

    always @(ps, start, div_done, mult_done, mode) begin
        ns = S0_idle;
        case (ps)
            S0_idle:                ns = (~start) ? S0_idle :
                                         mode     ? S2_start_div :
                                         S1_multiply;
            S1_multiply:            ns = mult_done ? S4_done : S1_multiply;
            S2_start_div:           ns = S3_wait_for_division;
            S3_wait_for_division:   ns = div_done ? S4_done : S3_wait_for_division;
            S4_done:                ns = S0_idle;
        endcase
    end
endmodule
*/

//this module is fixed
module hp_riscv__MDU_controller(
    input clk, 
    input rst, 
    input start, 
    input div_by_zero, 
    input mult_done, 
    input div_done, 
    input mode,
    output reg clr_dp, 
    output reg stall, 
    output reg start_div, 
    output reg mult_cen
);

    reg [2:0] ps, ns;
    localparam [2:0] S0_idle              = 3'd0, 
                     S1_multiply          = 3'd1, 
                     S2_start_div         = 3'd2, 
                     S3_wait_for_division = 3'd3;

    always @(posedge clk or posedge rst) begin
        if (rst)
            ps <= S0_idle;
        else
            ps <= ns;
    end 

    always @(*) begin
        clr_dp    = 1'b0;
        stall     = 1'b0;
        start_div = 1'b0;
        mult_cen  = 1'b0;

        case (ps)
            S0_idle: begin
                clr_dp = ~start; 
                //for deviding by zero fixed
                if (start && mode && div_by_zero)
                    stall = 1'b0;
                else
                    stall = start;
            end

            S1_multiply: begin
                mult_cen = 1'b1;
                stall    = ~mult_done; 
            end

            S2_start_div: begin
                start_div = 1'b1;
                stall     = 1'b1;
            end

            S3_wait_for_division: begin
                stall = ~(div_done | div_by_zero); 
            end

            default: begin
                clr_dp = 1'b1;
                stall  = 1'b0;
            end
        endcase
    end

    always @(*) begin
        ns = S0_idle;
        case (ps)
            S0_idle: begin
                if (~start)
                    ns = S0_idle;
                else if (mode)
                    ns = (div_by_zero) ? S0_idle : S2_start_div;
                else
                    ns = S1_multiply;
            end

            S1_multiply: begin
               
                ns = mult_done ? S0_idle : S1_multiply;
            end

            S2_start_div: begin
                ns = S3_wait_for_division;
            end

            S3_wait_for_division: begin
                ns = (div_done | div_by_zero) ? S0_idle : S3_wait_for_division;
            end

            default: ns = S0_idle;
        endcase
    end

endmodule