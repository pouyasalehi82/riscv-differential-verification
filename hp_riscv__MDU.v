/* First version By sadra team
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
//-- module name:		hp_riscv__MDU
//-- inputs:			clk, rst, srcA, srcB, func3, start
//-- outputs:			res_out, stall
//--
//-- Desrciption:		This module implements the M extension's Multiply Division Unit
//--			
//-----------------------------------------------------------------------------

module hp_riscv__MDU(clk, rst, srcA, srcB, func3, start, res_out, stall, div_by_zero, overflow);
    input [31:0] srcA, srcB;
    input clk, rst, start;
    input [2:0] func3;
    output stall, div_by_zero, overflow;
    output [31:0] res_out;

    wire A_sel, B_sel, res_sel, div_start, div_ready, mult_done, mult_cen, clr_dp, div_busy, div_done, dummy_div_by_zero;
    wire [32:0] A, B;
    wire [32:0] div_rem, div_res;
    wire [65:0] mult_res, mult_res_registered;

    assign A = A_sel ? {1'b0, srcA} : {srcA[31], srcA};
    assign B = B_sel ? {1'b0, srcB} : {srcB[31], srcB};
    assign res_out = (func3[2]) ? 
                                (res_sel ? div_rem [31:0]                :
                                           div_res [31:0])               :
                                (res_sel ? mult_res_registered [63:32]    :
                                          mult_res_registered [31:0]);
    
    assign div_by_zero = func3[2] & (~&srcB); // First version
    

    register_ld_sync_clr #(66) mult_res_reg (clk, rst, mult_done, clr_dp, mult_res, mult_res_registered);
    hp_riscv__MDU_LUT LUT (func3, A_sel, B_sel, res_sel);  
    // hp_riscv__DIV_unit div_unit(clk, rst, div_start, div_ready, A, B, div_rem, div_res);
    int_div #(33) div_unit (clk, clr_dp, div_start, 1'b0, A, B, div_busy, div_done, dummy_div_by_zero, div_res, div_rem);
    MUL_unit mult_unit(clk, rst, A, B, mult_res);
    hp_riscv__MDU_controller controller(clk, rst, start, div_by_zero, 
                                        mult_done, div_done, func3[2],
                                        clr_dp, stall, div_start, mult_cen);
    counter #(3) mult_cnt(clk, rst, clr_dp, mult_cen, mult_done);

endmodule
*/


//Pouya
module hp_riscv__MDU(clk, rst, srcA, srcB, func3, start, res_out, stall, div_by_zero, overflow);
    input [31:0] srcA, srcB;
    input clk, rst, start;
    input [2:0] func3;
    output stall, div_by_zero, overflow;
    output [31:0] res_out;

    wire A_sel, B_sel, res_sel, div_start, div_ready, mult_done, mult_cen, clr_dp, div_busy, div_done, dummy_div_by_zero;
    wire [32:0] A, B;
    wire [32:0] div_rem, div_res;
    wire [65:0] mult_res, mult_res_registered;

    assign A = A_sel ? {1'b0, srcA} : {srcA[31], srcA};
    assign B = B_sel ? {1'b0, srcB} : {srcB[31], srcB};

    
    assign div_by_zero = func3[2] & (~|srcB);

    // changed for deviding by zero
    wire [31:0] div_final_res = div_by_zero ? 32'hFFFFFFFF : div_res[31:0];
    wire [31:0] div_final_rem = div_by_zero ? srcA         : div_rem[31:0];

    wire [65:0] final_mult = mult_done ? mult_res : mult_res_registered;

    assign res_out = (func3[2]) ? 
                            (res_sel ? div_final_rem : div_final_res) :
                            (res_sel ? final_mult[63:32] : final_mult[31:0]);

    // port mismatch fixed
    register_ld_sync_clr #(66) mult_res_reg (
        .clk(clk), 
        .rst(rst), 
        .clr(clr_dp), 
        .load(mult_done), 
        .Q_in(mult_res), 
        .Q_out(mult_res_registered)
    );

    hp_riscv__MDU_LUT LUT (func3, A_sel, B_sel, res_sel);  
    
    int_div #(33) div_unit (clk, rst, div_start, 1'b0, A, B, div_busy, div_done, dummy_div_by_zero, div_res, div_rem);
    
    MUL_unit mult_unit(clk, rst, A, B, mult_res);
    
    hp_riscv__MDU_controller controller(clk, rst, start, div_by_zero, 
                                        mult_done, div_done, func3[2],
                                        clr_dp, stall, div_start, mult_cen);
                                        
    counter #(3) mult_cnt(clk, rst, clr_dp, mult_cen, mult_done);

endmodule