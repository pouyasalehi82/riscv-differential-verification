//-----------------------------------------------------------------------------
//-- 
//-- Project:			HP_RISC-V (High-Performance RISC-V)
//-- 
//-- Implemented by:	Saeed Safari, Sadra Ghavami, Alireza Saghaeian, Mohammad Amin Alinejad
//-- 					High-Performance Embedded Architecture Lab. (HiPEAL), 
//--					ECE School, College of Engineering, 
//--					University of Tehran
//--	
//-- Last update:		Aug 18, 2024
//--
//-----------------------------------------------------------------------------
//-- 
//-- module name:		hp_riscv__IF_stage
//-- inputs:			clk, rst, JALR_mux_out_EXE, stall_IF, PC_src_EXE
//-- outputs:			instr_IF, PC_IF
//--
//-- Desrciption:		Pipelined RiscV Instruction Fetch Stage
//--			
//-----------------------------------------------------------------------------
module hp_riscv__IF_stage #(
    parameter INST_MEM_SIZE = 10000
) (
    clk,
    rst,
    JALR_mux_out_EXE,
    stall_IF,
    PC_src_EXE,
    instr_IF,
    PC_IF,
    PC_plus4_IF,
    priv_mode,
    routine_src,
    routine_PC,
    instr_acc_fault_IF,
    instr_misalligned_IF
);
  input clk, rst, stall_IF, PC_src_EXE, routine_src;
  input [1:0] priv_mode;
  input [31:0] JALR_mux_out_EXE, routine_PC;
  output [31:0] instr_IF, PC_IF, PC_plus4_IF;
  output instr_acc_fault_IF, instr_misalligned_IF;

  wire [31:0] PC_next_IF, inst_addr, PC_jump_routine;
  wire[31:0] first_pc;//ADDED
  // PC Adder
  assign PC_plus4_IF = PC_IF + 32'd4;

  // PC Source Mux
  assign PC_next_IF = (PC_src_EXE | routine_src) ? PC_jump_routine : PC_plus4_IF;

  assign PC_jump_routine = (routine_src) ? routine_PC : JALR_mux_out_EXE;
  // PC Reg
  //   hp_riscv__pc_reg #(2528) PC (
 
 //FOR the ORIGINAL
/*
hp_riscv__pc_reg #(12288) PC (
      clk,
      rst,
      (~stall_IF),
      PC_next_IF,
      PC_IF
  );
*/


//Mine
hp_riscv__pc_reg PC (
    .clk(clk),
    .rst(rst),
    .en(~stall_IF),
    .d_in(PC_next_IF),
    .rst_val(first_pc),  // pass the first line from memory
    .d_out(PC_IF)
);


  // Instruction Memory
  hp_riscv__instruction_memory #(100000) inst_mem (
      PC_IF,
      instr_IF,
      first_pc //ADDED
  );

  hp_riscv__MPU #(0, 32'hFFFFFFFF) IM_MPU (
      PC_IF,
      priv_mode,
      3'b010,
      inst_addr,
      instr_acc_fault_IF,
      instr_misalligned_IF
  );
endmodule

// ORIGINAL Version
/*
module hp_riscv__pc_reg #(
    parameter integer rst_val = 0
) (
    input clk,
    rst,
    en,
    input [31:0] d_in,
    output reg [31:0] d_out
);
  always @(posedge clk, posedge rst) begin
    if (rst) d_out = rst_val;
    else if (en) d_out = d_in;
  end
endmodule
*/

module hp_riscv__pc_reg (
    input clk,
    input rst,
    input en,
    input [31:0] d_in,
    input [31:0] rst_val,  // <-- runtime reset input
    output reg [31:0] d_out
);
    always @(posedge clk or posedge rst) begin
        if (rst)
            d_out <= rst_val;  // use the value from memory
        else if (en)
            d_out <= d_in;
    end
endmodule

