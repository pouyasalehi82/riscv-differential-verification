//-----------------------------------------------------------------------------
//-- 
//-- Project:           HP_RISC-V (High-Performance RISC-V)
//-- 
//-- Implemented by:    Saeed Safari, Sadra Ghavami, Alireza Saghaeian, Mohammad Amin Alinejad
//--                    High-Performance Embedded Architecture Lab. (HiPEAL), 
//--                    ECE School, College of Engineering, 
//--                    University of Tehran
//--    
//-- Last update:       Aug 19, 2024
//--
//-----------------------------------------------------------------------------
//-- 
//-- module name:       hp_riscv__WB_stage
//-- inputs:            calc_result_WB, load_data_WB, PC_plus4_WB, result_src_WB
//-- outputs:           result_WB
//--
//-- Desrciption:       Pipelined RiscV Instruction write back stage
//--            
//-----------------------------------------------------------------------------

module hp_riscv__WB_stage(
    calc_result_WB, 
    load_data_WB, 
    PC_plus4_WB, 
    result_src_WB, 
    result_WB
`ifdef SIMULATION
    ,
    clk,          // [ADDED]
    reset,        // [ADDED]
    PC_WB,        // [ADDED]
    Inst_WB,      // [ADDED]
    valid_WB,     // [ADDED]
    RegWrite_WB,  // [ADDED]
    W_Addr_WB,    // [ADDED]
    MemWrite_WB,  // [ADDED]
    MemAddr_WB,   // [ADDED]
    MemWData_WB,  // [ADDED]
    CSR_We_WB,    // [ADDED]
    CSR_Addr_WB,  // [ADDED]
    CSR_WData_WB  // [ADDED]
`endif
);
    
    input [31:0] calc_result_WB, load_data_WB, PC_plus4_WB;
    input [1:0]  result_src_WB;

    output [31:0] result_WB;

`ifdef SIMULATION
    input clk;            // [ADDED]
    input reset;          // [ADDED]
    input [31:0] PC_WB;          // [ADDED]
    input [31:0] Inst_WB;        // [ADDED]
    input valid_WB;       // [ADDED]
    input RegWrite_WB;    // [ADDED]
    input [4:0] W_Addr_WB;      // [ADDED]
    input MemWrite_WB;    // [ADDED]
    input [31:0] MemAddr_WB;     // [ADDED]
    input [31:0] MemWData_WB;    // [ADDED]
    input CSR_We_WB;      // [ADDED]
    input [11:0] CSR_Addr_WB;    // [ADDED]
    input [31:0] CSR_WData_WB;   // [ADDED]
`endif

    assign result_WB = (result_src_WB == 2'b00) ? calc_result_WB :
                       (result_src_WB == 2'b01) ? load_data_WB   :
                       (result_src_WB == 2'b10) ? PC_plus4_WB    :
                                                  calc_result_WB ;


`ifdef SIMULATION
    PROCprint u_PROCprint (
        .clk (clk),
        .reset (reset),
        .PC_WB(PC_WB),
        .Inst_WB(Inst_WB),
        .valid_WB(valid_WB),
        .RegWrite_WB (RegWrite_WB),
        .W_Addr_WB(W_Addr_WB),
        .W_Data_WB (result_WB),    
        .MemWrite_WB (MemWrite_WB),
        .MemAddr_WB (MemAddr_WB),
        .MemWData_WB (MemWData_WB),
        .CSR_We_WB (CSR_We_WB),
        .CSR_Addr_WB (CSR_Addr_WB),
        .CSR_WData_WB (CSR_WData_WB)
    );
`endif

endmodule