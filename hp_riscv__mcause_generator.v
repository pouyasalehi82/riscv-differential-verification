//Sadre
//----------------------------------------------------------------------------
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
//-- module name:		hp_riscv__mstatus_generator
//-- inputs:			cause, 
//-- outputs:			mcause, offset
//--
//-- Desrciption:		This module implements mcause generator of Risc-V Multi-cycle version 
//--			
//-----------------------------------------------------------------------------
/*
module hp_riscv__mcause_generator(cause, mcause, offset);
    input[2:0] cause;

    output[31:0] mcause;
    output[31:0] offset;


    localparam[2:0] instr_addr_misaligned = 3'd0, instr_access_fault = 3'd1, illegal_instr = 3'd2, load_addr_misaligned = 3'd3,
                    load_access_fault = 3'd4, store_addr_misaligned = 3'd5, store_access_fault = 3'd6;

    localparam[30:0] exp_code_instr_addr_misaligned = 30'd0, exp_code_instr_access_fault = 30'd1, exp_code_illegal_instr = 30'd2, exp_code_load_addr_misaligned = 30'd4,
                     exp_code_load_access_fault = 30'd5, exp_code_store_addr_misaligned = 30'd6, exp_code_store_access_fault = 30'd7; 

    reg[30:0] exp_code;

    // Generate exeption code
    always @(*) begin
        case(cause) 
            instr_addr_misaligned : exp_code = exp_code_instr_addr_misaligned;

            instr_access_fault    : exp_code = exp_code_instr_access_fault;

            illegal_instr         : exp_code = exp_code_illegal_instr;

            load_addr_misaligned  : exp_code = exp_code_load_addr_misaligned;

            load_access_fault     : exp_code = exp_code_load_access_fault;

            store_addr_misaligned : exp_code = exp_code_store_addr_misaligned;

            store_access_fault    : exp_code = exp_code_store_access_fault;

            default               : exp_code = 0;
        endcase

    end

    // only exeption implemented
    assign mcause = {1'b0, exp_code};

    // cause * 4 is considered as offset
    assign offset = {1'b0, exp_code << 2};

endmodule
*/

//Pouya for ecall
module hp_riscv__mcause_generator(cause, mcause, offset);
    input [3:0] cause; //changed to 4 bit for ecall

    output [31:0] mcause;
    output [31:0] offset;

    localparam[3:0] instr_addr_misaligned = 4'd0, instr_access_fault = 4'd1, illegal_instr = 4'd2, load_addr_misaligned = 4'd4,
                    load_access_fault = 4'd5, store_addr_misaligned = 4'd6, store_access_fault = 4'd7,
                    ecall_from_m_mode = 4'd11; //we added ecall

    localparam[30:0] exp_code_instr_addr_misaligned = 30'd0, exp_code_instr_access_fault = 30'd1, exp_code_illegal_instr = 30'd2, 
                     exp_code_load_addr_misaligned = 30'd4, exp_code_load_access_fault = 30'd5, 
                     exp_code_store_addr_misaligned = 30'd6, exp_code_store_access_fault = 30'd7,
                     exp_code_ecall = 30'd11; 

    reg[30:0] exp_code;

    // Generate exception code
    always @(*) begin
        case(cause) 
            instr_addr_misaligned : exp_code = exp_code_instr_addr_misaligned;
            instr_access_fault    : exp_code = exp_code_instr_access_fault;
            illegal_instr         : exp_code = exp_code_illegal_instr;
            load_addr_misaligned  : exp_code = exp_code_load_addr_misaligned;
            load_access_fault     : exp_code = exp_code_load_access_fault;
            store_addr_misaligned : exp_code = exp_code_store_addr_misaligned;
            store_access_fault    : exp_code = exp_code_store_access_fault;
            ecall_from_m_mode     : exp_code = exp_code_ecall; //handling ecall
            default               : exp_code = 0;
        endcase
    end

    assign mcause = {1'b0, exp_code};
    assign offset = {1'b0, exp_code << 2};

endmodule