//-----------------------------------------------------------------------------
//-- 
//-- Project:			HP_RISC-V (High-Performance RISC-V)
//-- 
//-- Implemented by:	Saeed Safari, Alireza Saghaeian, Mohammad Amin Alinejad, Sadra Ghavami
//-- 					High-Performance Embedded Architecture Lab. (HiPEAL), 
//--					ECE School, College of Engineering, 
//--					University of Tehran
//--	
//-- Last update:		Sep 9, 2024
//--
//-----------------------------------------------------------------------------
//-- 
//-- module name:		hp_riscv__trap_handler
//-- inputs:			mem_acc_fault, misaligned_mem, illegal_instr, instr_acc_fault, misaligned_intr
//-- outputs:			start, cause, trap_mode, clr_changes 
//--
//-- Desrciption:		This module detects exceptions/xRet/interrupts and starts the routine 
//--			
//-----------------------------------------------------------------------------
module hp_riscv__trap_handler(clk, rst, start, cause, trap_mode, priv_mode, PC, PC_plus4, CSR_read_data, 
                              trap_flush, trap_stall, routine_PC, routine_src, read_sel, write_sel, 
                              CSR_trap_write, CSR_trap_data);
    input clk, rst, start;
    input [1:0] priv_mode;
    
    input [3:0] cause;     // change to 4 bit
    input [2:0] trap_mode;

    input [31:0] PC, PC_plus4, CSR_read_data;

    output trap_flush, trap_stall, CSR_trap_write, routine_src;
    output [3:0] read_sel, write_sel;
    output [31:0] CSR_trap_data, routine_PC;

    localparam [1:0] csr_mstatus = 2'd0, csr_machine_mode = 2'd3, csr_mcause = 2'd1, csr_PC = 2'd2;


    wire PC_ret;
    wire [1:0] CSR_src;
    wire [2:0] mstatus_mode;
    wire [31:0] addr_vector, addr_direct, routine_addr, offset, mcause, mstatus_next;

    //changed for exception
    wire is_interrupt = (trap_mode == 3'd1); 

    assign addr_direct = {CSR_read_data[31:2], 2'd0};
    assign addr_vector = {CSR_read_data[31:2], 2'd0} + offset;

    // changed for exception
    assign routine_addr = (CSR_read_data[0] & is_interrupt) ? addr_vector : addr_direct;
    
    assign routine_PC = PC_ret ? CSR_read_data : routine_addr;

    assign CSR_trap_data = (CSR_src == 2'b00) ? mstatus_next :
                           (CSR_src == 2'b01) ? mcause :
                           (CSR_src == 2'b10) ? PC :
                           (CSR_src == 2'b11) ? 32'd3 : 32'd0;

    hp_riscv__mcause_generator mcause_gen(.cause(cause), .mcause(mcause), .offset(offset));

    hp_riscv__mstatus_generator mstatus_gen(.clk(clk), .rst(rst), .mstatus_prev(CSR_read_data), 
                                            .mstatus_mode(mstatus_mode), .priv_mode(priv_mode), .mstatus_next(mstatus_next));

    hp_riscv__trap_controller controller(.clk(clk), .rst(rst), .start(start), .trap_mode(trap_mode),
                                         .trap_stall(trap_stall), .trap_flush(trap_flush), .CSR_trap_write(CSR_trap_write), .routine_src(routine_src), .PC_ret(PC_ret),
                                         .CSR_src(CSR_src), .CSR_write_sel(write_sel), .CSR_read_sel(read_sel),
                                         .mstatus_mode(mstatus_mode));
endmodule