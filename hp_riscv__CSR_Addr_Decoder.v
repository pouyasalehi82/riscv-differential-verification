//-----------------------------------------------------------------------------
//-- 
//-- Project:			HP_RISC-V (High-Performance RISC-V)
//-- 
//-- Implemented by:	Saeed Safari, Alireza Saghaeian, Mohammad Amin Alinejad, Sadra Ghavami
//-- 					High-Performance Embedded Architecture Lab. (HiPEAL), 
//--					ECE School, College of Engineering, 
//--					University of Tehran
//--	
//-- Last update:		Sep 1, 2024
//--
//-----------------------------------------------------------------------------
//-- 
//-- module name:		hp_riscv__CSR_Addr_Decoder
//-- inputs:			addr_in, read_sel, write_sel
//-- outputs:			read_addr, write_addr
//--
//-- Desrciption:		This module changes ISA addresses to available addresses 
//--			
//-----------------------------------------------------------------------------

module hp_riscv__CSR_Addr_Decoder(read_addr_in, write_addr_in, read_sel, write_sel, read_addr, write_addr);
    input [11:0] read_addr_in, write_addr_in;
    input [3:0] read_sel, write_sel;

    output reg [3:0] read_addr, write_addr;

    reg [3:0] encoded_read_addr, encoded_write_addr;

    localparam [3:0] encoded_mstatus_adr = 4'd0 , encoded_mcause_adr = 4'd1, encoded_mtvec_adr = 4'd2, encoded_mie_adr = 4'd3,
                     encoded_mip_adr = 4'd4, encoded_mepc_adr = 4'd5, encoded_mscratch_adr = 4'd6, encoded_priv_mode_addr = 4'd7,
                     encoded_mhartid_adr =4'd8;  //We Added this part
    
    

    localparam [11:0] mstatus_adr = 12'h300 , mcause_adr = 12'h342, mtvec_adr = 12'h305, mie_adr = 12'h304,
                      mip_adr = 12'h344, mepc_adr = 12'h341, mscratch_adr = 12'h340,mhartid_adr=12'hF14; //Added mhartid  //for printing

    localparam [3:0] idle = 4'd0, mstatus = 4'd1, mcause = 4'd2, mtvec = 4'd3, mie = 4'd4,
                     mip = 4'd5, mepc = 4'd6, mscratch = 4'd7, priv_mode = 4'd8;

    // Encode address into CSR address space using LUT
    always @(*) begin
        case (read_addr_in)
            mstatus_adr : encoded_read_addr = encoded_mstatus_adr;
            mcause_adr  : encoded_read_addr = encoded_mcause_adr;
            mtvec_adr   : encoded_read_addr = encoded_mtvec_adr;
            mie_adr     : encoded_read_addr = encoded_mie_adr;
            mip_adr     : encoded_read_addr = encoded_mip_adr;
            mepc_adr    : encoded_read_addr = encoded_mepc_adr;
            mscratch_adr: encoded_read_addr = encoded_mscratch_adr;
            mhartid_adr : encoded_read_addr = encoded_mhartid_adr;  //we Added this part
            default     : encoded_read_addr = 4'd0;
        endcase
    end

     // Encode address into CSR address space using LUT
    always @(*) begin
        case (write_addr_in)
            mstatus_adr : encoded_write_addr = encoded_mstatus_adr;
            mcause_adr  : encoded_write_addr = encoded_mcause_adr;
            mtvec_adr   : encoded_write_addr = encoded_mtvec_adr;
            mie_adr     : encoded_write_addr = encoded_mie_adr;
            mip_adr     : encoded_write_addr = encoded_mip_adr;
            mepc_adr    : encoded_write_addr = encoded_mepc_adr;
            mscratch_adr: encoded_write_addr = encoded_mscratch_adr;
            mhartid_adr : encoded_write_addr = encoded_mhartid_adr;  //we Added this part
            default     : encoded_write_addr = 4'd0;
        endcase
    end

    // Select read address
    always @(*) begin
        case (read_sel)
            idle      : read_addr = encoded_read_addr;
            mstatus   : read_addr = encoded_mstatus_adr;
            mcause    : read_addr = encoded_mcause_adr;
            mtvec     : read_addr = encoded_mtvec_adr;
            mie       : read_addr = encoded_mie_adr;
            mip       : read_addr = encoded_mip_adr;
            mepc      : read_addr = encoded_mepc_adr;
            mscratch  : read_addr = encoded_mscratch_adr;
            priv_mode : read_addr = encoded_priv_mode_addr;
            default   : read_addr = 4'b0;
        endcase
    end

    // Select write address
    always @(*) begin
        case (write_sel)
            idle      : write_addr = encoded_write_addr;
            mstatus   : write_addr = encoded_mstatus_adr;
            mcause    : write_addr = encoded_mcause_adr;
            mtvec     : write_addr = encoded_mtvec_adr;
            mie       : write_addr = encoded_mie_adr;
            mip       : write_addr = encoded_mip_adr;
            mepc      : write_addr = encoded_mepc_adr;
            mscratch  : write_addr = encoded_mscratch_adr;
            priv_mode : write_addr = encoded_priv_mode_addr;
            default   : write_addr = 4'b0;
        endcase
    end

endmodule