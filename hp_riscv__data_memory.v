//-----------------------------------------------------------------------------
//-- 
//-- Project:			HP_RISC-V (High-Performance RISC-V)
//-- 
//-- Implemented by:	Saeed Safari, Sadra Ghavami, Alireza Saghaeian, Mohammad Amin Alinejad
//-- 					High-Performance Embedded Architecture Lab. (HiPEAL), 
//--					ECE School, College of Engineering, 
//--					University of Tehran
//--	
//-- Last update:		Aug 19, 2024
//--
//-----------------------------------------------------------------------------
//-- 
//-- module name:		hp_riscv__data_mem
//-- inputs:			clk, rst, A, WD, WE, Write_Mode
//-- outputs:			RD
//--
//-- Desrciption:		Standard RISC-V data Memory with variable size
//--			
//-----------------------------------------------------------------------------
// Version 1

/*
module hp_riscv__data_memory #(parameter size = 2048) (clk, rst, A, WD, WE, RE, Write_Mode, RD);
    input clk, WE, RE, rst;
    input [31:0] A, WD;
    input [2:0] Write_Mode;
    output [31:0] RD;

    localparam SB = 3'b000, SH = 3'b001, SW = 3'b010;
    
    reg [7:0] mem [0:size * 4 -1];
    wire[31:0] address;
    
    integer i;
    

    always @(posedge clk, posedge rst) begin
        if(rst) begin
            for(i = 0; i < size * 4; i = i + 1) mem[i] =8'd0;
        end
        if(WE) begin
            case (Write_Mode)
                SB: mem[address] = WD[7:0];
                SH: {mem[address + 32'd1], mem[address]} = WD[15:0];
                SW: {mem[address + 32'd3], mem[address + 32'd2], mem[address + 32'd1], mem[address]} = WD;
            endcase
        end
        else;
    end

    // assign address = {A[31:2], 2'b00};
    assign address = A;
    assign RD = RE ? {mem[address + 32'd3], mem[address + 32'd2], mem[address + 32'd1], mem[address]} : 32'd0;
   
endmodule

*/

module hp_riscv__data_memory #(parameter size = 2048) (clk, rst, A, WD, WE, RE, Write_Mode, RD);
    input clk, WE, RE, rst;
    input [31:0] A, WD;
    input [2:0] Write_Mode;
    output [31:0] RD;

    localparam SB = 3'b000, SH = 3'b001, SW = 3'b010;
    
    reg [7:0] mem [0:size * 4 -1];
    wire [31:0] address;
    
    integer i;
    
    initial begin
        for (i = 0; i < size * 4; i = i + 1)
            mem[i] = 8'd0;
        $readmemh("data.dat", mem);
    end

    always @(posedge clk) begin
        if (WE) begin
            case (Write_Mode)
                SB: mem[address] = WD[7:0];
                SH: begin
                    mem[address]= WD[7:0];
                    mem[address + 32'd1] = WD[15:8];
                end
                SW: begin
                    mem[address] = WD[7:0];
                    mem[address + 32'd1] = WD[15:8];
                    mem[address + 32'd2] = WD[23:16];
                    mem[address + 32'd3] = WD[31:24];
                end
            endcase
        end
    end

   // changed, we added to better compare between logs
   assign address = (A >= 32'h80000000) ? (A - 32'h80000000) : A;
    assign RD = RE ? {mem[address + 32'd3], mem[address + 32'd2], mem[address + 32'd1], mem[address]} : 32'd0;
   
endmodule
