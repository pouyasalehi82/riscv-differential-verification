//-----------------------------------------------------------------------------
//-- 
//-- Project:     HP_RISC-V (High-Performance RISC-V)
//-- 
//-- Implemented by:  Saeed Safari, Alireza Saghaeian, Mohammad Amin Alinejad, Sadra Ghavami
//--          High-Performance Embedded Architecture Lab. (HiPEAL), 
//--          ECE School, College of Engineering, 
//--          University of Tehran
//--  
//-- Last update:   Aug 19, 2024
//--
//-----------------------------------------------------------------------------
//-- 
//-- module name:   hp_riscv__MEM_stage
//-- inputs:      clk, rst, mem_write_MEM, calc_result_MEM, write_data_MEM, func3_MEM,
//--
//-- outputs:           load_data_MEM
//-- Desrciption:   Pipelined Risc-V MEM Stage
//--      
//-----------------------------------------------------------------------------
module hp_riscv__MEM_stage #(
    parameter MEM_SIZE = 100000
) (
    clk,
    rst,
    mem_write_MEM,
    calc_result_MEM,
    write_data_MEM,
    func3_MEM,
    load_data_MEM,
    xRet_MEM,
    ret_mode_MEM,
    mem_read_MEM,
    CSR_write_MEM,
    reg_write_MEM,
    illegal_instr_MEM,
    instr_acc_fault_MEM,
    misaligned_intr_MEM,
    priv_mode,
    reg_write_enable_MEM,
    CSR_write_enable_MEM,
    trap_handler_start_MEM,
    trap_handler_cause_MEM,
    trap_handler_mode_MEM
);
  input clk, rst, mem_write_MEM,
        xRet_MEM ,mem_read_MEM, CSR_write_MEM, reg_write_MEM, illegal_instr_MEM, instr_acc_fault_MEM, misaligned_intr_MEM;
  input [1:0] ret_mode_MEM, priv_mode;
  input [2:0] func3_MEM;
  input [31:0] calc_result_MEM, write_data_MEM;

  output reg_write_enable_MEM, CSR_write_enable_MEM, trap_handler_start_MEM;
  //changed to 4 bit
  output [3:0] trap_handler_cause_MEM; 
  output [2:0] trap_handler_mode_MEM;

  output [31:0] load_data_MEM;

  wire clr_changes_MEM, read_enable_MEM, write_enable_MEM, mem_acc_fault_MEM, misaligned_mem_MEM;
  wire [31:0] read_data_MEM, mem_addr_MEM;

  assign reg_write_enable_MEM = reg_write_MEM & (~clr_changes_MEM);
  assign CSR_write_enable_MEM = CSR_write_MEM & (~clr_changes_MEM);
  assign read_enable_MEM = mem_read_MEM & (~clr_changes_MEM);
  assign write_enable_MEM = mem_write_MEM & (~clr_changes_MEM);


  hp_riscv__data_memory #(MEM_SIZE) data_mem (
      .clk(clk),
      .rst(rst),
      .A(calc_result_MEM),
      .WD(write_data_MEM),
      .WE(write_enable_MEM),
      .RE(read_enable_MEM),
      .Write_Mode(func3_MEM),
      .RD(read_data_MEM)
  );

  hp_riscv__LHU load_handler (
      .res_in(read_data_MEM),
      .load_mode(func3_MEM),
      .res_out(load_data_MEM)
  );

  hp_riscv__MPU #(32'h00000000, 32'hFFFFFFFF) mem_MPU (
      .Addr_in(calc_result_MEM),
      .priv_mode(priv_mode),
      .func3(func3_MEM),
      .Addr_out(mem_addr_MEM),
      .acc_fault(mem_acc_fault_MEM),
      .misaligned(misaligned_mem_MEM)
  );

  hp_riscv__trap_detector trap_detector (
      .xRet(xRet_MEM),
      .ret_mode(ret_mode_MEM),
      .mem_acc_fault(mem_acc_fault_MEM),
      .misaligned_mem(misaligned_mem_MEM),
      .illegal_instr(illegal_instr_MEM),
      .instr_acc_fault(instr_acc_fault_MEM),
      .misaligned_intr(misaligned_intr_MEM),
      .mem_read(mem_read_MEM),
      .mem_write(mem_write_MEM),
      .start(trap_handler_start_MEM),
      .cause(trap_handler_cause_MEM),
      .trap_mode(trap_handler_mode_MEM),
      .clr_changes(clr_changes_MEM)
  );
endmodule