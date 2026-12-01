//First version Sadra
/*

//-----------------------------------------------------------------------------
//-- 
//-- Project:			HP_RISC-V (High-Performance RISC-V)
//-- 
//-- Implemented by:	Saeed Safari, Alireza Saghaeian, Mohammad Amin Alinejad, Sadra Ghavami
//-- 					High-Performance Embedded Architecture Lab. (HiPEAL), 
//--					ECE School, College of Engineering, 
//--					University of Tehran
//--	
//-- Last update:		Aug 19, 2024
//--
//-----------------------------------------------------------------------------
//-- 
//-- module name:		hp_riscv__hazard_unit
//-- inputs:			reg_write_MEM, reg_write_WB, PC_src_EXE, 
//--                    rs1_ID, rs2_ID, rs1_EXE, rs2_EXE, rd_EXE, rd_MEM, rd_WB,
//-- outputs:			stall_IF, stall_ID, flush_ID, flush_EXE,
//--                    forwardA_EXE, forwardB_EXE
//-- Desrciption:		Forwarding and branch 
//--			
//-----------------------------------------------------------------------------
module hp_riscv__hazard_unit(rs1_ID, rs2_ID, rs1_EXE, rs2_EXE, 
                             rd_EXE, result_src_EXE, rd_MEM, reg_write_MEM, CSR_write_MEM,
                             rd_WB, reg_write_WB, PC_src_EXE,stall_IF, stall_ID, flush_ID, flush_EXE, 
                             CSR_addr_EXE, CSR_addr_MEM, forward_CSR_EXE, forwardA_EXE, forwardB_EXE);
    input reg_write_MEM, reg_write_WB, PC_src_EXE, CSR_write_MEM;
    input [1:0] result_src_EXE;
    input [4:0] rs1_ID, rs2_ID, rs1_EXE, rs2_EXE, rd_EXE, rd_MEM, rd_WB;
    input [11:0] CSR_addr_EXE, CSR_addr_MEM; 
    output reg stall_IF, stall_ID, flush_ID, flush_EXE;
    output reg forward_CSR_EXE;
    output reg [1:0] forwardA_EXE, forwardB_EXE;

    always @(reg_write_MEM, reg_write_WB, rd_MEM, rd_WB, rs1_EXE) begin
        forwardA_EXE = 2'b00;
        if (reg_write_MEM && rs1_EXE == rd_MEM)
            forwardA_EXE = 2'b10;
        else if(reg_write_WB && rs1_EXE == rd_WB)
            forwardA_EXE = 2'b01;
    end

    always @(reg_write_MEM, reg_write_WB, rd_MEM, rd_WB, rs2_EXE) begin
        forwardB_EXE = 2'b00;
        if (reg_write_MEM && rs2_EXE == rd_MEM)
            forwardB_EXE = 2'b10;
        else if(reg_write_WB && rs2_EXE == rd_WB)
            forwardB_EXE = 2'b01;
    end

    always @(CSR_write_MEM, CSR_addr_EXE, CSR_addr_MEM) begin
        forward_CSR_EXE = 1'b0;
        if (CSR_write_MEM && CSR_addr_EXE == CSR_addr_MEM)
            forward_CSR_EXE = 1'b1;
    end
        
    always @(PC_src_EXE, result_src_EXE, rs1_ID, rs2_ID, rd_EXE) begin
        {stall_IF, stall_ID, flush_ID, flush_EXE} = 4'd0;
        if(PC_src_EXE)
            {flush_ID, flush_EXE} = 2'b11;
        else if((result_src_EXE == 2'b01) & ((rs1_ID == rd_EXE) | (rs2_ID == rd_EXE)))
            {stall_IF, stall_ID, flush_EXE} = 3'b111;    
    end

endmodule

*/

module hp_riscv__hazard_unit(rs1_ID, rs2_ID, rs1_EXE, rs2_EXE, 
                             rd_EXE, result_src_EXE, rd_MEM, reg_write_MEM, CSR_write_MEM,
                             rd_WB, reg_write_WB, PC_src_EXE,stall_IF, stall_ID, flush_ID, flush_EXE, 
                             CSR_addr_EXE, CSR_addr_MEM, forward_CSR_EXE, forwardA_EXE, forwardB_EXE);
    input reg_write_MEM, reg_write_WB, PC_src_EXE, CSR_write_MEM;
    input [1:0] result_src_EXE;
    input [4:0] rs1_ID, rs2_ID, rs1_EXE, rs2_EXE, rd_EXE, rd_MEM, rd_WB;
    input [11:0] CSR_addr_EXE, CSR_addr_MEM; 
    output reg stall_IF, stall_ID, flush_ID, flush_EXE;
    output reg forward_CSR_EXE;
    output reg [1:0] forwardA_EXE, forwardB_EXE;

    always @(reg_write_MEM, reg_write_WB, rd_MEM, rd_WB, rs1_EXE) begin
        forwardA_EXE = 2'b00;
        //added, check to not write in register zero
        if (reg_write_MEM && (rs1_EXE == rd_MEM) && (rs1_EXE != 5'd0))
            forwardA_EXE = 2'b10;
        else if(reg_write_WB && (rs1_EXE == rd_WB) && (rs1_EXE != 5'd0))
            forwardA_EXE = 2'b01;
    end

    always @(reg_write_MEM, reg_write_WB, rd_MEM, rd_WB, rs2_EXE) begin
        forwardB_EXE = 2'b00;
        //changed
        if (reg_write_MEM && (rs2_EXE == rd_MEM) && (rs2_EXE != 5'd0))
            forwardB_EXE = 2'b10;
        else if(reg_write_WB && (rs2_EXE == rd_WB) && (rs2_EXE != 5'd0))
            forwardB_EXE = 2'b01;
    end

    always @(CSR_write_MEM, CSR_addr_EXE, CSR_addr_MEM) begin
        forward_CSR_EXE = 1'b0;
        if (CSR_write_MEM && CSR_addr_EXE == CSR_addr_MEM)
            forward_CSR_EXE = 1'b1;
    end
        
    always @(PC_src_EXE, result_src_EXE, rs1_ID, rs2_ID, rd_EXE) begin
        {stall_IF, stall_ID, flush_ID, flush_EXE} = 4'd0;
        if(PC_src_EXE)
            {flush_ID, flush_EXE} = 2'b11;
        
        else if((result_src_EXE == 2'b01) & (((rs1_ID == rd_EXE) & (rs1_ID != 5'd0)) | ((rs2_ID == rd_EXE) & (rs2_ID != 5'd0))))
            {stall_IF, stall_ID, flush_EXE} = 3'b111;    
    end

endmodule