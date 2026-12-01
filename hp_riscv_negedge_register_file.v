//-----------------------------------------------------------------------------
//-- 
//-- Project:			HP_RISC-V (High-Performance RISC-V)
//-- 
//-- Implemented by:	Saeed Safari, Sadra Ghavami, Alireza Saghaeian, Mohammad Amin Alinejad
//-- 					High-Performance Embedded Architecture Lab. (HiPEAL), 
//--					ECE School, College of Engineering, 
//--					University of Tehran
//--	
//-- Last update:		Aug 24, 2024
//--
//-----------------------------------------------------------------------------
//-- 
//-- module name:		hp_riscv__register_file
//-- inputs:			clk, rst, WE3, A1, A2, A3, WD3
//-- outputs:			RD1, RD2
//--
//-- Desrciption:		Standard RISC-V Register File
//--			
//-----------------------------------------------------------------------------

module hp_riscv__negedge_register_file (
    clk,
    rst,
    WE3,
    A1,
    A2,
    A3,
    WD3,
    RD1,
    RD2
);
  input clk, rst, WE3;
  input [4:0] A1, A2, A3;
  input [31:0] WD3;
  output [31:0] RD1, RD2;

  reg [31:0] reg_file[0:31];
  integer i;

  initial begin
    for (i = 0; i < 32; i = i + 1) reg_file[i] = 32'd0;
    reg_file[2] = 32'd2048;
  end

  always @(negedge clk) begin
    if (rst) begin
      for (i = 0; i < 32; i = i + 1) begin
        if (i == 2) reg_file[i] = 32'd2048;
        else reg_file[i] = 32'd0;
      end
    end else if (WE3) begin
      if (A3 != 0) begin
        reg_file[A3] = WD3;
      end
    end
  end

  assign RD1 = reg_file[A1];
  assign RD2 = reg_file[A2];
endmodule