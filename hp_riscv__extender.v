//-----------------------------------------------------------------------------
//-- 
//-- Project:			HP_RISC-V (High-Performance RISC-V)
//-- 
//-- Implemented by:	Saeed Safari, Sadra Ghavami, Alireza Saghaeian, Mohammad Amin Alinejad
//-- 					High-Performance Embedded Architecture Lab. (HiPEAL), 
//--					ECE School, College of Engineering, 
//--					University of Tehran
//--	
//-- Last update:		Jun 5, 2024
//--
//-----------------------------------------------------------------------------
//-- 
//-- module name:		hp_riscv__extender
//-- inputs:			inst, imm_src
//-- outputs:			imm
//--
//-- Desrciption:		Standard RISC-V imm Extender
//--			
//-----------------------------------------------------------------------------

module hp_riscv__extender(inst, imm_src, imm);
    // input [23:0] inst;
    input [24:0] inst;
    input [2:0] imm_src;
    output reg [31:0] imm;
    
    localparam[2:0] imm_src_I_type = 3'b000, imm_src_U_type = 3'b001,
                    imm_src_J_type = 3'b010, imm_src_B_type = 3'b011, 
                    imm_src_S_type = 3'b100, imm_src_I_Sh_Type = 3'b110,
                    imm_src_I_CSR_Type = 3'b111;

    always @(*) begin
        case (imm_src)
            // imm_src_B_type: imm = {{20{inst[23]}}, inst[0], inst[22:17], inst[4:1], 1'b0};
            imm_src_B_type: imm = {{20{inst[24]}}, inst[0], inst[23:18], inst[4:1], 1'b0};
            // imm_src_I_type: imm = {{20{inst[23]}}, inst[23:12]};
            imm_src_I_type: imm = {{20{inst[24]}}, inst[24:13]};
            // imm_src_J_type: imm = {{12{inst[23]}}, inst[23], inst[12], inst[22:13], inst[11:4]};
            imm_src_J_type: imm = {{11{inst[24]}}, inst[24], inst[12:5], inst[13], inst[23:14], 1'b0};
            // imm_src_S_type: imm = {{20{inst[23]}},inst[23:12], inst[4:0]};
            imm_src_S_type: imm = {{20{inst[24]}}, inst[24:18], inst[4:0]};
            // imm_src_U_type: imm = {inst[23:4], 12'd0};
            imm_src_U_type: imm = {inst[24:5], 12'd0};
            // imm_src_I_Sh_Type: imm = {27'd0, inst[16:12]};
            imm_src_I_Sh_Type: imm = {27'd0, inst[17:13]};
            imm_src_I_CSR_Type: imm = {27'd0, inst[12:8]};
            default: imm = 32'd0;
        endcase
    end
endmodule
    