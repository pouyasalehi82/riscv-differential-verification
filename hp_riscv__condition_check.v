//-----------------------------------------------------------------------------
//-- 
//-- Project:			HP_RISC-V (High-Performance RISC-V)
//-- 
//-- Implemented by:	Saeed Safari, Alireza Saghaeian, Mohammad Amin Alinejad, Sadra Ghavami
//-- 					High-Performance Embedded Architecture Lab. (HiPEAL), 
//--					ECE School, College of Engineering, 
//--					University of Tehran
//--	
//-- Last update:		May 2, 2024
//--
//-----------------------------------------------------------------------------
//-- 
//-- module name:		hp_riscv__condition_check
//-- inputs:			func3, branch, slt, n, z, ov, c
//-- outputs:			cond_check
//--
//-- Desrciption:		This module implements the condition chcker for branch and slt instructions
//--                    of Risc-V Multi-cycle version 
//--			
//-----------------------------------------------------------------------------

module hp_riscv__condition_check(func3, branch, slt, n, z, ov, c, cond_check);
    input [2:0] func3;
    input branch, slt, n, z, ov, c;
    output reg cond_check;
    
    localparam[2:0] func3_beq = 3'b000, func3_bne = 3'b001, func3_blt = 3'b100,
                    func3_bge = 3'b101, func3_bltu = 3'b110, func3_bgeu = 3'b111,
                    func3_slt = 3'b010, func3_sltu = 3'b011;

    always @(*) begin
        cond_check = 1'b0;
        if(branch) begin
            case (func3)
                func3_beq: cond_check = z;
                func3_bne: cond_check = ~z;
                func3_blt: cond_check = n ^ ov ;
                func3_bge: cond_check = ~(n ^ ov);
                func3_bltu: cond_check = c & (~z);
                func3_bgeu: cond_check = ~c; 
            endcase
        end
        else if(slt) begin
            case (func3)
                func3_slt: cond_check = n ^ ov;
                func3_sltu: cond_check = c & (~z);
            endcase 
        end
    end
endmodule