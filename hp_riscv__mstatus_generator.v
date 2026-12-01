//sadra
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
//-- module name:		hp_riscv__mstatus_generator
//-- inputs:			clk, rst, mstatus_prev, mstatus_mode, priv_mode 
//-- outputs:			mstatus_next
//--
//-- Desrciption:		This module implements mstatus generator of Risc-V Multi-cycle version 
//--			
//-----------------------------------------------------------------------------
/*
module hp_riscv__mstatus_generator(clk, rst, mstatus_prev, mstatus_mode, priv_mode, mstatus_next);
    
    input clk, rst;
    input[31:0] mstatus_prev;
    input[1:0] priv_mode;
    input[2:0] mstatus_mode;

    output reg[31:0] mstatus_next;



    localparam[2:0] EXP_MODE = 3'b000, MRET_MODE = 3'b001, MPP_MODE = 3'b010; 

    localparam MACHINE = 2'b11, SUPERVISOR = 2'b01, USER = 2'b00;


    // Machine Previous Privileged Mode
    reg[1:0] MPP;
    
    // Register MPP
    always @(posedge clk, posedge rst) begin
        
        if(rst)

            MPP <= 2'b11;

        else if(mstatus_mode == MRET_MODE)

            MPP <= mstatus_prev[12:11];

        else;

    end

    // Generate mstatus 
    always @(*) begin
        case(mstatus_mode) 

            EXP_MODE  : mstatus_next = {mstatus_prev[31:13], priv_mode, mstatus_prev[10:8], mstatus_prev[3], mstatus_prev[6:4], 1'b0, mstatus_prev[1:0]};

            MRET_MODE : mstatus_next = {mstatus_prev[31:13], MACHINE, mstatus_prev[10:8], 1'b0, mstatus_prev[6:4], mstatus_prev[7], mstatus_prev[1:0]};

            MPP_MODE  : mstatus_next = {30'b0, MPP};

            default   : mstatus_next = mstatus_prev;

        endcase
    end

endmodule
*/

//Pouya
module hp_riscv__mstatus_generator(clk, rst, mstatus_prev, mstatus_mode, priv_mode, mstatus_next);
    
    input clk, rst;
    input [31:0] mstatus_prev;
    input [1:0] priv_mode;
    input [2:0] mstatus_mode;

    output reg [31:0] mstatus_next;

    localparam [2:0] EXP_MODE = 3'b000, MRET_MODE = 3'b001, MPP_MODE = 3'b010; 
    localparam MACHINE = 2'b11, SUPERVISOR = 2'b01, USER = 2'b00;

    reg [1:0] MPP;
    
    always @(posedge clk , posedge rst) begin
        if(rst)
            MPP <= 2'b11;
        else if(mstatus_mode == MRET_MODE)
            MPP <= mstatus_prev[12:11];
    end

    // changed
    always @(*) begin
        if (mstatus_mode == EXP_MODE) begin
            mstatus_next = mstatus_prev;
            mstatus_next[12:11] = priv_mode;       // MPP
            mstatus_next[7]     = mstatus_prev[3]; // MPIE = MIE
            mstatus_next[3]     = 1'b0;            // MIE = 0
        end 
        else if (mstatus_mode == MRET_MODE) begin
            mstatus_next = mstatus_prev;
            mstatus_next[12:11] = MACHINE;         
            mstatus_next[7]     = 1'b1;            // MPIE = 1
            mstatus_next[3]     = mstatus_prev[7]; // MIE = MPIE
        end 
        else if (mstatus_mode == MPP_MODE) begin
            mstatus_next = {30'd0, MPP};
        end 
        else begin
            mstatus_next = mstatus_prev;
        end
    end

endmodule