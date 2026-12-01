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
//-- module name:		hp_riscv__CSR
//-- inputs:			clk, rst, A1, A2, WD2, write
//-- outputs:			RD1, priv_mode
//--
//-- Desrciption:		This module contains control & status registers (csr)
//--			
//-----------------------------------------------------------------------------

/*
module hp_riscv__CSR(clk, rst, A1, A2, WD2, write, priv_mode, RD1);
    input clk, rst, write;
    input [3:0] A1, A2;  //Added from 3bit to 4 bit
    input [31:0] WD2;
    output [31:0] RD1;
    output reg[1:0] priv_mode;

    reg [31:0] registers [0:7];
    reg [3:0] i;

    localparam MACHINE = 2'b11, SUPERVISOR = 2'b01, USER = 2'b00;

    wire priv_read_acc, priv_write_acc;
    assign priv_read_acc = &A1;
    assign priv_write_acc = &A2;

    always @(negedge clk, posedge rst) begin
        if(rst) begin
            for (i = 0; i < 8; i = i + 1) 
                registers[i] = 32'd0;
        end
        else if(write) 
            registers[A2] = WD2;
    end
    always @(negedge clk, posedge rst) begin
        if(rst)
            priv_mode = MACHINE;
        else if(write & priv_write_acc)
            priv_mode = WD2[1:0];
    end
    assign RD1 = (priv_read_acc) ? 32'd0 : registers[A1];
endmodule

*/

//Pouya
module hp_riscv__CSR(clk, rst, A1, A2, WD2, write, priv_mode, RD1);
    input clk, rst, write;
    input [3:0] A1, A2;  
    input [31:0] WD2;
    output [31:0] RD1;
    output reg[1:0] priv_mode;

    reg [31:0] registers [0:15];
    integer i; 

    localparam MACHINE = 2'b11, SUPERVISOR = 2'b01, USER = 2'b00;

    wire priv_read_acc, priv_write_acc;
    assign priv_read_acc  = &A1;
    assign priv_write_acc = &A2;

    always @(negedge clk, posedge rst) begin
        if(rst) begin
            for (i = 0; i < 16; i = i + 1) 
                registers[i] <= 32'd0;
        end
        else if(write) 
            registers[A2] <= WD2;
    end

    always @(negedge clk, posedge rst) begin
        if(rst)
            priv_mode <= MACHINE;
        else if(write & priv_write_acc)
            priv_mode <= WD2[1:0];
    end

    assign RD1 = (priv_read_acc) ? 32'd0 : registers[A1];
endmodule