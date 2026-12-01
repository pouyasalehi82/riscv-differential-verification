//-----------------------------------------------------------------------------
//-- 
//-- Project:			HP_RISC-V (High-Performance RISC-V)
//-- 
//-- Implemented by:	Saeed Safari, Alireza Saghaeian, Mohammad Amin Alinejad, Sadra Ghavami
//-- 					High-Performance Embedded Architecture Lab. (HiPEAL), 
//--					ECE School, College of Engineering, 
//--					University of Tehran
//--	
//-- Last update:		Aug 18, 2024
//--
//-----------------------------------------------------------------------------
//-- 
//-- module name:		hp_riscv__trap_controller
//-- inputs:			clk, rst, start, trap_mode
//--
//-- Desrciption:		This module controls the trap handler unit
//--			
//-----------------------------------------------------------------------------
module hp_riscv__trap_controller(clk, rst, start, trap_mode, 
                                 trap_stall, trap_flush, CSR_trap_write, routine_src, PC_ret,
                                 CSR_src, CSR_write_sel, CSR_read_sel, 
                                 mstatus_mode);
    input clk, rst, start;
    input [2:0] trap_mode;
    output reg trap_stall, trap_flush,CSR_trap_write, routine_src, PC_ret;
    output reg [1:0] CSR_src;
    output reg [2:0] mstatus_mode;
    output reg [3:0] CSR_write_sel, CSR_read_sel;

    reg [2:0] ns, ps;
    
    localparam [2:0] S0_Idle = 3'd0, S1_mepc_update = 3'd1, 
                     S2_mstatus_read_write = 3'd2, S3_update_priv = 3'd3,
                     S4_mcause_and_jump = 3'd4, S5_mstat_update = 3'd5,
                     S6_MPP_to_priv = 3'd6, S7_mret = 3'd7;
    localparam [2:0] trap_exception_mode = 3'd0, trap_intrrupt_mode = 3'd1, trap_mRet_mode = 3'd2, trap_uRet_mode = 3'd3, trap_sRet_mode = 3'd4;
    localparam [2:0] mstatus_EXP_MODE = 3'b000, mstatus_MRET_MODE = 3'b001, mstatus_MPP_MODE = 3'b010;
    localparam [1:0] csr_mstatus = 2'd0, csr_machine_mode = 2'd3, csr_mcause = 2'd1, csr_PC = 2'd2;
    localparam [3:0] idle = 4'd0, mstatus = 4'd1, mcause = 4'd2, mtvec = 4'd3, mie = 4'd4,
                     mip = 4'd5, mepc = 4'd6, mscratch = 4'd7, priv_mode = 4'd8;

    always @(posedge clk, posedge rst) begin
        if (rst)
            ps = S0_Idle;
        else
            ps = ns;
    end

    always @(ps, start, trap_mode) begin
        case (ps)
            S0_Idle:                    ns = (~start) ? S0_Idle : //Added
                                             (trap_mode == trap_exception_mode) ? S1_mepc_update :
                                             (trap_mode == trap_mRet_mode) ? S5_mstat_update :
                                             S0_Idle;
            S1_mepc_update:             ns = S2_mstatus_read_write;
            S2_mstatus_read_write:      ns = S3_update_priv;
            S3_update_priv:             ns = S4_mcause_and_jump;
            S4_mcause_and_jump:         ns = S0_Idle;
            S5_mstat_update:            ns = S6_MPP_to_priv;
            S6_MPP_to_priv:             ns = S7_mret;
            S7_mret:                    ns = S0_Idle;
            default: ns = S0_Idle;
        endcase
    end

    always @(ps, start) begin
        {trap_stall, trap_flush, CSR_trap_write, routine_src, PC_ret, CSR_src, CSR_write_sel, CSR_read_sel, mstatus_mode} = 18'd0; 
        case (ps)
            S0_Idle:                    trap_stall = start;
            S1_mepc_update:             {CSR_src, CSR_trap_write, CSR_write_sel, trap_stall} = {csr_PC, 1'b1, mepc, 1'b1};
            S2_mstatus_read_write: {CSR_src, CSR_trap_write, CSR_write_sel, CSR_read_sel, mstatus_mode, trap_stall} = {csr_mstatus, 1'b1, mstatus, mstatus, mstatus_EXP_MODE, 1'b1}; //fixed
            S3_update_priv:             {CSR_src, CSR_trap_write, CSR_write_sel, trap_stall} = {csr_machine_mode, 1'b1, priv_mode, 1'b1};
            S4_mcause_and_jump:         {CSR_src, CSR_trap_write, routine_src, CSR_write_sel, CSR_read_sel, trap_flush} = {csr_mcause, 1'b1, 1'b1, mcause, mtvec, 1'b1};
            S5_mstat_update:            {CSR_src, CSR_trap_write, CSR_write_sel, CSR_read_sel, mstatus_mode, trap_stall} = {csr_mstatus, 1'b1, mstatus, mstatus, mstatus_MRET_MODE, 1'b1};
            S6_MPP_to_priv:             {CSR_src, mstatus_mode, CSR_write_sel, CSR_trap_write, trap_stall} = {csr_mstatus, mstatus_MPP_MODE, priv_mode, 1'b1, 1'b1};
            S7_mret:                    {routine_src, PC_ret, CSR_read_sel, trap_flush} = {2'b11, mepc, 1'b1};
            default:                    {trap_stall, trap_flush, CSR_trap_write, routine_src, PC_ret, CSR_src, CSR_write_sel, CSR_read_sel, mstatus_mode} = 18'd0; 
        endcase
    end
endmodule