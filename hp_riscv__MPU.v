//Sadra
//-----------------------------------------------------------------------------
//-- 
//-- Project:			HP_RISC-V (High-Performance RISC-V)
//-- 
//-- Implemented by:	Saeed Safari, Alireza Saghaeian, Mohammad Amin Alinejad, Sadra Ghavami
//-- 					High-Performance Embedded Architecture Lab. (HiPEAL), 
//--					ECE School, College of Engineering, 
//--					University of Tehran
//--	
//-- Last update:		Aug 11, 2024
//--
//-----------------------------------------------------------------------------
//-- 
//-- module name:		hp_riscv__MPU
//-- inputs:			Addr_in, priv_mode
//-- outputs:			Addr_out, acc_fault, misaligned
//--
//-- Desrciption:		This module is the memory protection unit which checks address before passing it to the memory
//--			
//-----------------------------------------------------------------------------
/*
module hp_riscv__MPU #(
    parameter integer START_ADDRESS = 0,
    parameter integer END_ADDRESS   = 2000000
) (
    Addr_in,
    priv_mode,
    func3,
    Addr_out,
    acc_fault,
    misaligned
);
  input [31:0] Addr_in;
  input [1:0] priv_mode;
  input [2:0] func3;
  output [31:0] Addr_out;
  output reg acc_fault;
  output reg misaligned;
  localparam SB = 3'b000, SH = 3'b001, SW = 3'b010;
  always @(Addr_in) begin
    acc_fault = 1'b0;
    if (Addr_in > END_ADDRESS | Addr_in < START_ADDRESS) acc_fault = 1'b1;
  end
  //   assign misaligned = Addr_in[0] | Addr_in[1];
  always @(*) begin
    misaligned = 1'b0;
    case (func3)
      SH: misaligned = Addr_in[0];
      SW: misaligned = Addr_in[0] | Addr_in[1];
      default: misaligned = 1'b0;
    endcase
  end
  assign Addr_out = (acc_fault | misaligned) ? 32'd0 : Addr_in;

endmodule
*/

//Pouya with ecall

module hp_riscv__MPU #(
    parameter integer START_ADDRESS = 0,
    parameter integer END_ADDRESS   = 2000000
) (
    Addr_in,
    priv_mode,
    func3,
    Addr_out,
    acc_fault,
    misaligned
);
  input [31:0] Addr_in;
  input [1:0] priv_mode;
  input [2:0] func3;
  output [31:0] Addr_out;
  output reg acc_fault;
  output reg misaligned;
  localparam SB = 3'b000, SH = 3'b001, SW = 3'b010;
  always @(Addr_in) begin
    acc_fault = 1'b0;
    if (Addr_in > END_ADDRESS | Addr_in < START_ADDRESS) acc_fault = 1'b1;
  end
  // changed, assign misaligned = Addr_in[0] | Addr_in[1];
  always @(*) begin
    misaligned = 1'b0;
    case (func3)
      SH: misaligned = Addr_in[0];
      SW: misaligned = Addr_in[0] | Addr_in[1];
      default: misaligned = 1'b0;
    endcase
  end
  assign Addr_out = (acc_fault | misaligned) ? 32'd0 : Addr_in;

endmodule