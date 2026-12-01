//-----------------------------------------------------------------------------
//-- 
//-- Project:			HP_RISC-V (High-Performance RISC-V)
//-- 
//-- Implemented by:	Saeed Safari, Alireza Saghaeian, Mohammad Amin Alinejad, Sadra Ghavami
//-- 					High-Performance Embedded Architecture Lab. (HiPEAL), 
//--					ECE School, College of Engineering, 
//--					University of Tehran
//--	
//-- Last update:		Aug 18, 2024
//--
//-----------------------------------------------------------------------------
//-- 
//-- module name:		hp_riscv__RV32IM_pipelined
//-- inputs:			clk, rst
//--
//-- Desrciption:		This module implements the whole RiscV pipelined processor
//--			
//-----------------------------------------------------------------------------

//in this code print module is in MEM Stage
/*
`define MEM_SIZE 20000
`define INST_MEM_SIZE 10000
`define DATA_SIZE 96//32
module hp_riscv__RV32IM_pipelined(clk, rst);
    input clk, rst;
    
    // IF Stage Wires:
    wire instr_acc_fault_IF, instr_misalligned_IF;
    wire [31:0] instr_IF, PC_IF, PC_plus4_IF;

    // ID Stage Wires:
    wire reg_write_ID, PC_update_ID,
         branch_ID, slt_ID, srcU_ID, 
         mem_write_ID, JAL_src_ID, ALU_srcA_ID,
         CSR_write_ID, CSR_sel_ID, 
         instr_acc_fault_ID, instr_misalligned_ID, mem_read_ID, xRet_ID, illegal_instr_ID, MD_op_ID;
    wire [1:0] result_src_ID, ALU_srcB_ID, ret_mode_ID;
    wire [2:0] func3_ID;
    wire [3:0] ALU_control_ID;
    wire [4:0] rs1_ID, rs2_ID, rd_ID;
    wire [11:0] CSR_addr_ID;
    wire [31:0] RD1_ID, RD2_ID, imm_ext_ID,
                instr_ID, PC_ID, PC_plus4_ID;

    // EXE Stage Wires:
    wire reg_write_EXE, PC_update_EXE,
         branch_EXE, slt_EXE, srcU_EXE, 
         mem_write_EXE, JAL_src_EXE, ALU_srcA_EXE,
         PC_src_EXE, CSR_write_EXE, CSR_sel_EXE,
         instr_acc_fault_EXE, instr_misalligned_EXE, mem_read_EXE, xRet_EXE, illegal_instr_EXE,
         MD_op_EXE, MD_stall_EXE;
    wire [1:0] result_src_EXE, ALU_srcB_EXE, 
               priv_mode_EXE, ret_mode_EXE;
    wire [2:0] func3_EXE;
    wire [3:0] ALU_control_EXE;
    wire [4:0] rs1_EXE, rs2_EXE, rd_EXE;
    wire [11:0] CSR_addr_EXE;
    wire [31:0] RD1_EXE, RD2_EXE, imm_ext_EXE,
                PC_EXE, PC_plus4_EXE,
                JALR_mux_out_EXE, calc_result_EXE,
                write_data_EXE, CSR_write_data_EXE,
                CSR_read_data_EXE;

    // Mem Stage Wires:
    wire reg_write_MEM, mem_write_MEM, CSR_write_MEM,

         reg_write_en_MEM, CSR_write_en_MEM,
         instr_acc_fault_MEM, instr_misalligned_MEM, mem_read_MEM, xRet_MEM, illegal_instr_MEM,
         trap_handler_start_MEM;
    wire [1:0] result_src_MEM, ret_mode_MEM;
    wire [2:0] func3_MEM,
               trap_handler_cause_MEM, trap_handler_mode_MEM;
    wire [4:0] rd_MEM;
    wire [11:0] CSR_addr_MEM;
    wire [31:0] calc_result_MEM, write_data_MEM, PC_plus4_MEM,
                load_data_MEM, CSR_write_data_MEM, PC_MEM;

    // WB Stage Wires:
    wire reg_write_WB, CSR_write_WB;
    wire [1:0] result_src_WB;
    wire [4:0] rd_WB;
    wire [11:0] CSR_addr_WB;
    wire [31:0] result_WB, PC_plus4_WB, calc_result_WB, load_data_WB, CSR_write_data_WB;



// =========================================================
// Simulation Signals Pipelining for WB Print Module
// =========================================================
`ifdef SIMULATION
    reg [31:0] PC_WB_sim;
    reg [31:0] Inst_WB_sim;
    reg        valid_WB_sim;

    reg        MemWrite_WB_sim;
    reg [31:0] MemAddr_WB_sim;
    reg [31:0] MemWData_WB_sim;

    reg        CSR_We_WB_sim;
    reg [11:0] CSR_Addr_WB_sim;
    reg [31:0] CSR_WData_WB_sim;

    //--------------------------------------
// For the PROCprint module
//--------------------------------------
always @(posedge clk) begin
  if (rst) begin
    id_pc_P    <= 32'b0; id_instr_P    <= 32'b0;
    ex_pc_P    <= 32'b0; ex_instr_P    <= 32'b0;
    mem_pc_P   <= 32'b0; mem_instr_P   <= 32'b0;
  end else begin
    // IF to ID stage registers update
    if (!stall_ID) begin
      if (flush_ID) begin
        id_pc_P    <= 32'b0;
        id_instr_P <= 32'b0;
      end else begin
        id_pc_P    <= PC_IF;
        id_instr_P <= instr_IF;
      end
    end

    // ID to EXE stage registers update
    if (!stall_EXE) begin
      if (flush_EXE) begin
        ex_pc_P    <= 32'b0;
        ex_instr_P <= 32'b0;
      end else begin
        ex_pc_P    <= id_pc_P;
        ex_instr_P <= id_instr_P;
      end
    end

    // EXE to MEM stage registers update
    if (!stall_MEM) begin
      if (flush_MEM) begin
        mem_pc_P    <= 32'b0;
        mem_instr_P <= 32'b0;
      end else begin
        mem_pc_P    <= ex_pc_P;
        mem_instr_P <= ex_instr_P;
      end
    end
  end
end



    always @(posedge clk or posedge reset) begin
        if (reset) begin
            PC_WB_sim       <= 32'b0;
            Inst_WB_sim     <= 32'b0;
            valid_WB_sim    <= 1'b0;

            MemWrite_WB_sim <= 1'b0;
            MemAddr_WB_sim  <= 32'b0;
            MemWData_WB_sim <= 32'b0;

            CSR_We_WB_sim   <= 1'b0;
            CSR_Addr_WB_sim <= 12'b0;
            CSR_WData_WB_sim<= 32'b0;
        end else begin
            PC_WB_sim       <= PC_MEM;
            Inst_WB_sim     <= Inst_MEM;
            valid_WB_sim    <= valid_MEM; 

            MemWrite_WB_sim <= MemWrite_MEM;  
            MemAddr_WB_sim  <= alu_result_MEM; 
            MemWData_WB_sim <= write_data_MEM; 

            CSR_We_WB_sim   <= CSR_We_MEM;
            CSR_Addr_WB_sim <= CSR_Addr_MEM;
            CSR_WData_WB_sim<= CSR_WData_MEM;
        end
    end
`endif



   //Added for printing module
   //************************************
    reg [31:0] id_pc_P, id_instr_P;
    reg [31:0] ex_pc_P, ex_instr_P;
    reg [31:0] mem_pc_P, mem_instr_P;
   //************************************

    // Hazard Unit Wires:
    wire hazard_stall_IF, hazard_stall_ID, hazard_flush_ID, hazard_flush_EXE;
    wire forward_CSR_EXE;
    wire [1:0] forwardA_EXE, forwardB_EXE;

     // Trap Handler Wires:
     wire trap_routine_src, trap_flush, trap_stall, CSR_trap_write;
     wire [3:0] trap_read_sel, trap_write_sel;
     wire [31:0] trap_routine_PC, CSR_trap_data;

     // Stage Clear/Stall:
     wire stall_IF, stall_ID, stall_EXE, stall_MEM, stall_WB,
          flush_ID, flush_EXE, flush_MEM;
    
//--------------------------------------
// For the PROCprint module
//--------------------------------------
always @(posedge clk) begin
  if (rst) begin
    id_pc_P    <= 32'b0; id_instr_P    <= 32'b0;
    ex_pc_P    <= 32'b0; ex_instr_P    <= 32'b0;
    mem_pc_P   <= 32'b0; mem_instr_P   <= 32'b0;
  end else begin
    // IF to ID stage registers update
    if (!stall_ID) begin
      if (flush_ID) begin
        id_pc_P    <= 32'b0;
        id_instr_P <= 32'b0;
      end else begin
        id_pc_P    <= PC_IF;
        id_instr_P <= instr_IF;
      end
    end

    // ID to EXE stage registers update
    if (!stall_EXE) begin
      if (flush_EXE) begin
        ex_pc_P    <= 32'b0;
        ex_instr_P <= 32'b0;
      end else begin
        ex_pc_P    <= id_pc_P;
        ex_instr_P <= id_instr_P;
      end
    end

    // EXE to MEM stage registers update
    if (!stall_MEM) begin
      if (flush_MEM) begin
        mem_pc_P    <= 32'b0;
        mem_instr_P <= 32'b0;
      end else begin
        mem_pc_P    <= ex_pc_P;
        mem_instr_P <= ex_instr_P;
      end
    end
  end
end


//--------------------------------------------------
//--------------end of printing module--------------
//--------------------------------------------------

      // IF Stage:
    hp_riscv__IF_stage #(`INST_MEM_SIZE) 
                       IF_stage (.clk(clk), .rst(rst), .JALR_mux_out_EXE(JALR_mux_out_EXE),
                                 .stall_IF(stall_IF), .PC_src_EXE(PC_src_EXE), 
                                 .instr_IF(instr_IF), .PC_IF(PC_IF), 
                                 .PC_plus4_IF(PC_plus4_IF),
                                 // Added after exception extension
                                 .priv_mode(priv_mode_EXE), .routine_src(trap_routine_src), .routine_PC(trap_routine_PC), 
                                 .instr_acc_fault_IF(instr_acc_fault_IF), .instr_misalligned_IF(instr_misalligned_IF));
    // ID Stage Reg:
    register_ld_sync_clr #(98) ID_stage_reg (.clk(clk), .rst(rst), .clr(flush_ID), .load(~stall_ID),
                                                .Q_in({instr_IF, PC_IF, PC_plus4_IF, instr_acc_fault_IF, instr_misalligned_IF}),
                                                .Q_out({instr_ID, PC_ID, PC_plus4_ID, instr_acc_fault_ID, instr_misalligned_ID}));

    // ID Stage
    hp_riscv__ID_stage ID_stage (.clk(clk), .rst(rst), .instr_ID(instr_ID), .reg_write_WB(reg_write_WB), 
                           .result_WB(result_WB), .reg_write_ID(reg_write_ID), .PC_update_ID(PC_update_ID),
                           .branch_ID(branch_ID), .slt_ID(slt_ID), .srcU_ID(srcU_ID), 
                           .mem_write_ID(mem_write_ID), .JAL_src_ID(JAL_src_ID), .ALU_srcA_ID(ALU_srcA_ID), 
                           .ALU_srcB_ID(ALU_srcB_ID), .result_src_ID(result_src_ID), .RD1_ID(RD1_ID), .RD2_ID(RD2_ID),
                           .imm_ext_ID(imm_ext_ID), .func3_ID(func3_ID), .ALU_control_ID(ALU_control_ID),
                           .rs1_ID(rs1_ID), .rs2_ID(rs2_ID), .rd_ID(rd_ID), .rd_WB(rd_WB), .CSR_addr_ID(CSR_addr_ID),
                           .CSR_write_ID(CSR_write_ID), .CSR_sel_ID(CSR_sel_ID),
                           // Added after exception extension
                           .mem_read_ID(mem_read_ID), .priv_mode(priv_mode_EXE), .ret_mode_ID(ret_mode_ID), .xret_ID(xRet_ID), .illegal_instr_ID(illegal_instr_ID),
                           .MD_op_ID(MD_op_ID));

    // EXE Stage Reg:
    register_ld_sync_clr #(216) EXE_stage_reg (.clk(clk), .rst(rst), .clr(flush_EXE), .load(~stall_EXE),
                                             .Q_in({reg_write_ID, result_src_ID, PC_update_ID,
                                                  branch_ID, slt_ID, srcU_ID, mem_write_ID, 
                                                  JAL_src_ID, ALU_srcA_ID, ALU_srcB_ID, RD1_ID, RD2_ID, 
                                                  PC_ID, imm_ext_ID, func3_ID, rs1_ID, 
                                                  rs2_ID, rd_ID, PC_plus4_ID, ALU_control_ID,
                                                  CSR_addr_ID, CSR_write_ID, CSR_sel_ID,
                                                  instr_acc_fault_ID, instr_misalligned_ID, mem_read_ID, xRet_ID, illegal_instr_ID, ret_mode_ID, MD_op_ID}),
                                             .Q_out({reg_write_EXE, result_src_EXE, PC_update_EXE,
                                                  branch_EXE, slt_EXE, srcU_EXE, mem_write_EXE, 
                                                  JAL_src_EXE, ALU_srcA_EXE, ALU_srcB_EXE, RD1_EXE, RD2_EXE, 
                                                  PC_EXE, imm_ext_EXE, func3_EXE, rs1_EXE, 
                                                  rs2_EXE, rd_EXE, PC_plus4_EXE, ALU_control_EXE,
                                                  CSR_addr_EXE, CSR_write_EXE, CSR_sel_EXE,
                                                  instr_acc_fault_EXE, instr_misalligned_EXE, mem_read_EXE, xRet_EXE, illegal_instr_EXE, ret_mode_EXE, MD_op_EXE}));
     // EXE Stage:
     hp_riscv__EXE_stage EXE_stage(.clk(clk), .rst(rst), .reg_write_EXE(reg_write_EXE), .result_src_EXE(result_src_EXE), 
                                   .forwardA_EXE(forwardA_EXE), .forwardB_EXE(forwardB_EXE), .forward_CSR_EXE(forward_CSR_EXE), 
                                   .PC_update_EXE(PC_update_EXE), .branch_EXE(branch_EXE), 
                                   .slt_EXE(slt_EXE), .mem_write_EXE(mem_write_EXE), 
                                   .srcU_EXE(srcU_EXE), .JAL_src_EXE(JAL_src_EXE), 
                                   .ALU_srcA_EXE(ALU_srcA_EXE), .ALU_srcB_EXE(ALU_srcB_EXE), 
                                   .ALU_control_EXE(ALU_control_EXE), 
                                   .CSR_write_data_WB(CSR_write_data_WB),
                                   .RD1_EXE(RD1_EXE), .RD2_EXE(RD2_EXE), 
                                   .result_WB(result_WB), .calc_result_MEM(calc_result_MEM), 
                                   .PC_EXE(PC_EXE), .imm_ext_EXE(imm_ext_EXE), 
                                   .func3_EXE(func3_EXE), .PC_src_EXE(PC_src_EXE), 
                                   .calc_result_EXE(calc_result_EXE), .write_data_EXE(write_data_EXE), 
                                   .JALR_mux_out_EXE(JALR_mux_out_EXE), .CSR_addr_EXE(CSR_addr_EXE), .CSR_addr_WB(CSR_addr_WB),
                                   .CSR_write_WB(CSR_write_WB), .CSR_sel_EXE(CSR_sel_EXE), .CSR_write_data_EXE(CSR_write_data_EXE),
                                   .CSR_write_data_MEM(CSR_write_data_MEM),
                                   // Added after exception extension:
                                   .priv_mode_EXE(priv_mode_EXE), .CSR_trap_write_EXE(CSR_trap_write), .CSR_trap_data_EXE(CSR_trap_data), 
                                   .CSR_write_sel_EXE(trap_write_sel), .CSR_read_sel_EXE(trap_read_sel), .CSR_read_data_EXE(CSR_read_data_EXE),
                                   // M Extension:
                                   .MD_op_EXE(MD_op_EXE), .MD_stall_EXE(MD_stall_EXE));
     // MEM Stage Reg:
     register_ld_sync_clr #(192) MEM_stage_reg(.clk(clk), .rst(rst), .clr(flush_MEM), .load(~stall_MEM),
                                                    .Q_in({reg_write_EXE, result_src_EXE, mem_write_EXE,
                                                           calc_result_EXE, write_data_EXE, func3_EXE, 
                                                           rd_EXE, PC_plus4_EXE, CSR_write_EXE, CSR_addr_EXE, CSR_write_data_EXE, 
                                                           instr_acc_fault_EXE, instr_misalligned_EXE, mem_read_EXE, xRet_EXE, illegal_instr_EXE, ret_mode_EXE, PC_EXE}),
                                                    .Q_out({reg_write_MEM, result_src_MEM, mem_write_MEM,
                                                           calc_result_MEM, write_data_MEM, func3_MEM, 
                                                           rd_MEM, PC_plus4_MEM, CSR_write_MEM, CSR_addr_MEM, CSR_write_data_MEM,
                                                           instr_acc_fault_MEM, instr_misalligned_MEM, mem_read_MEM, xRet_MEM, illegal_instr_MEM, ret_mode_MEM, PC_MEM}));
     // MEM Stage:
     hp_riscv__MEM_stage #(`MEM_SIZE) MEM_stage(.clk(clk), .rst(rst), 
                                                .mem_write_MEM(mem_write_MEM), .calc_result_MEM(calc_result_MEM),
                                                .write_data_MEM(write_data_MEM), .func3_MEM(func3_MEM), 
                                                .load_data_MEM(load_data_MEM),.mem_pc_in(mem_pc_P),.mem_instr_in(mem_instr_P),
                                                .stall_MEM(stall_MEM),.flush_MEM(flush_MEM),.RDM(rd_MEM),
                                                // Added after exception extension
                                                .xRet_MEM(xRet_MEM), .ret_mode_MEM(ret_mode_MEM), .mem_read_MEM(mem_read_MEM), 
                                                .CSR_write_MEM(CSR_write_MEM), .reg_write_MEM(reg_write_MEM), .illegal_instr_MEM(illegal_instr_MEM),
                                                .instr_acc_fault_MEM(instr_acc_fault_MEM), .misaligned_intr_MEM(instr_misalligned_MEM), .priv_mode(priv_mode_EXE),
                                                .reg_write_enable_MEM(reg_write_en_MEM), .CSR_write_enable_MEM(CSR_write_en_MEM), .trap_handler_start_MEM(trap_handler_start_MEM), 
                                                .trap_handler_cause_MEM(trap_handler_cause_MEM), .trap_handler_mode_MEM(trap_handler_mode_MEM));
     // WB Stage Reg:
     register_ld #(149)  WB_stage_reg(.clk(clk), .rst(rst), .load(~stall_WB),
                                .Q_in({reg_write_en_MEM, result_src_MEM, calc_result_MEM, load_data_MEM, rd_MEM,
                                 PC_plus4_MEM, CSR_write_en_MEM, CSR_addr_MEM, CSR_write_data_MEM}), 
                                .Q_out({reg_write_WB, result_src_WB, calc_result_WB, load_data_WB, rd_WB,
                                 PC_plus4_WB, CSR_write_WB, CSR_addr_WB, CSR_write_data_WB}));
     // WB Stage:
     hp_riscv__WB_stage WB_stage(.calc_result_WB(calc_result_WB), .load_data_WB(load_data_WB), .PC_plus4_WB(PC_plus4_WB),
                                 .result_src_WB(result_src_WB), .result_WB(result_WB));


     // Hazard Unit:
     hp_riscv__hazard_unit hazard_unit(.rs1_ID(rs1_ID), .rs2_ID(rs2_ID), 
                                       .rs1_EXE(rs1_EXE), .rs2_EXE(rs2_EXE), 
                                       .rd_EXE(rd_EXE), .result_src_EXE(result_src_EXE), 
                                       .rd_MEM(rd_MEM), .reg_write_MEM(reg_write_MEM), .CSR_write_MEM(CSR_write_MEM), 
                                       .rd_WB(rd_WB), .reg_write_WB(reg_write_WB),
                                       .CSR_addr_EXE(CSR_addr_EXE), .CSR_addr_MEM(CSR_addr_MEM), 
                                       .PC_src_EXE(PC_src_EXE), .stall_IF(hazard_stall_IF), 
                                       .stall_ID(hazard_stall_ID), .flush_ID(hazard_flush_ID),
                                       .flush_EXE(hazard_flush_EXE), 
                                       .forwardA_EXE(forwardA_EXE), .forwardB_EXE(forwardB_EXE), .forward_CSR_EXE(forward_CSR_EXE));

     // Trap Handler:
     hp_riscv__trap_handler trap_handler(.clk(clk), .rst(rst), .start(trap_handler_start_MEM), .cause(trap_handler_cause_MEM), 
                                         .trap_mode(trap_handler_mode_MEM), .priv_mode(priv_mode_EXE), .PC(PC_MEM), .PC_plus4(PC_plus4_MEM),
                                         .CSR_read_data(CSR_read_data_EXE), .trap_flush(trap_flush), .trap_stall(trap_stall), 
                                         .routine_PC(trap_routine_PC), .routine_src(trap_routine_src), .read_sel(trap_read_sel), .write_sel(trap_write_sel),
                                         .CSR_trap_write(CSR_trap_write), .CSR_trap_data(CSR_trap_data));

     // Flush/Clear Generation:
     assign stall_IF = hazard_stall_IF | trap_stall | MD_stall_EXE;
     assign stall_ID = hazard_stall_ID | trap_stall | MD_stall_EXE;
     assign stall_EXE = trap_stall | MD_stall_EXE;
     assign stall_MEM = trap_stall | MD_stall_EXE;
     assign stall_WB = MD_stall_EXE;
     assign flush_ID = hazard_flush_ID | trap_flush;
     assign flush_EXE = hazard_flush_EXE | trap_flush;
     assign flush_MEM = trap_flush;
     
endmodule
*/


//Great its in WB
/*
//-----------------------------------------------------------------------------
//-- 
//-- Project:     HP_RISC-V (High-Performance RISC-V)
//-- 
//-- Implemented by:  Saeed Safari, Alireza Saghaeian, Mohammad Amin Alinejad, Sadra Ghavami
//--          High-Performance Embedded Architecture Lab. (HiPEAL), 
//--          ECE School, College of Engineering, 
//--          University of Tehran
//--  
//-- Last update:   Aug 18, 2024
//--
//-----------------------------------------------------------------------------
//-- 
//-- module name:   hp_riscv__RV32IM_pipelined
//-- inputs:      clk, rst
//--
//-- Desrciption:   This module implements the whole RiscV pipelined processor
//--      
//-----------------------------------------------------------------------------
`define MEM_SIZE 20000
`define INST_MEM_SIZE 10000
`define DATA_SIZE 96//32

module hp_riscv__RV32IM_pipelined(clk, rst);
    input clk, rst;
    
    // IF Stage Wires:
    wire instr_acc_fault_IF, instr_misalligned_IF;
    wire [31:0] instr_IF, PC_IF, PC_plus4_IF;

    // ID Stage Wires:
    wire reg_write_ID, PC_update_ID,
         branch_ID, slt_ID, srcU_ID, 
         mem_write_ID, JAL_src_ID, ALU_srcA_ID,
         CSR_write_ID, CSR_sel_ID, 
         instr_acc_fault_ID, instr_misalligned_ID, mem_read_ID, xRet_ID, illegal_instr_ID, MD_op_ID;
    wire [1:0] result_src_ID, ALU_srcB_ID, ret_mode_ID;
    wire [2:0] func3_ID;
    wire [3:0] ALU_control_ID;
    wire [4:0] rs1_ID, rs2_ID, rd_ID;
    wire [11:0] CSR_addr_ID;
    wire [31:0] RD1_ID, RD2_ID, imm_ext_ID,
                instr_ID, PC_ID, PC_plus4_ID;

    // EXE Stage Wires:
    wire reg_write_EXE, PC_update_EXE,
         branch_EXE, slt_EXE, srcU_EXE, 
         mem_write_EXE, JAL_src_EXE, ALU_srcA_EXE,
         PC_src_EXE, CSR_write_EXE, CSR_sel_EXE,
         instr_acc_fault_EXE, instr_misalligned_EXE, mem_read_EXE, xRet_EXE, illegal_instr_EXE,
         MD_op_EXE, MD_stall_EXE;
    wire [1:0] result_src_EXE, ALU_srcB_EXE, 
                priv_mode_EXE, ret_mode_EXE;
    wire [2:0] func3_EXE;
    wire [3:0] ALU_control_EXE;
    wire [4:0] rs1_EXE, rs2_EXE, rd_EXE;
    wire [11:0] CSR_addr_EXE;
    wire [31:0] RD1_EXE, RD2_EXE, imm_ext_EXE,
                PC_EXE, PC_plus4_EXE,
                JALR_mux_out_EXE, calc_result_EXE,
                write_data_EXE, CSR_write_data_EXE,
                CSR_read_data_EXE;

    // Mem Stage Wires:
    wire reg_write_MEM, mem_write_MEM, CSR_write_MEM,
         reg_write_en_MEM, CSR_write_en_MEM,
         instr_acc_fault_MEM, instr_misalligned_MEM, mem_read_MEM, xRet_MEM, illegal_instr_MEM,
         trap_handler_start_MEM;
    wire [1:0] result_src_MEM, ret_mode_MEM;
    wire [2:0] func3_MEM,
                trap_handler_cause_MEM, trap_handler_mode_MEM;
    wire [4:0] rd_MEM;
    wire [11:0] CSR_addr_MEM;
    wire [31:0] calc_result_MEM, write_data_MEM, PC_plus4_MEM,
                load_data_MEM, CSR_write_data_MEM, PC_MEM;

    // WB Stage Wires:
    wire reg_write_WB, CSR_write_WB;
    wire [1:0] result_src_WB;
    wire [4:0] rd_WB;
    wire [11:0] CSR_addr_WB;
    wire [31:0] result_WB, PC_plus4_WB, calc_result_WB, load_data_WB, CSR_write_data_WB;

    // Hazard Unit Wires:
    wire hazard_stall_IF, hazard_stall_ID, hazard_flush_ID, hazard_flush_EXE;
    wire forward_CSR_EXE;
    wire [1:0] forwardA_EXE, forwardB_EXE;

    // Trap Handler Wires:
    wire trap_routine_src, trap_flush, trap_stall, CSR_trap_write;
    wire [3:0] trap_read_sel, trap_write_sel;
    wire [31:0] trap_routine_PC, CSR_trap_data;

    // Stage Clear/Stall:
    wire stall_IF, stall_ID, stall_EXE, stall_MEM, stall_WB,
         flush_ID, flush_EXE, flush_MEM;


// =========================================================
// Simulation Signals Pipelining for WB Print Module
// =========================================================
`ifdef SIMULATION
    reg [31:0] PC_WB_sim;            // [ADDED]
    reg [31:0] Inst_WB_sim;          // [ADDED]
    reg        valid_WB_sim;         // [ADDED]

    reg        MemWrite_WB_sim;      // [ADDED]
    reg [31:0] MemAddr_WB_sim;       // [ADDED]
    reg [31:0] MemWData_WB_sim;      // [ADDED]

    reg        CSR_We_WB_sim;        // [ADDED]
    reg [11:0] CSR_Addr_WB_sim;      // [ADDED]
    reg [31:0] CSR_WData_WB_sim;     // [ADDED]

    // Instruction Tracking Pipeline
    reg [31:0] id_pc_P, id_instr_P;  // [ADDED]
    reg [31:0] ex_pc_P, ex_instr_P;  // [ADDED]
    reg [31:0] mem_pc_P, mem_instr_P;// [ADDED]

    always @(posedge clk) begin      // [ADDED]
        if (rst) begin               // [ADDED]
            id_pc_P          <= 32'b0; id_instr_P       <= 32'b0;   // [ADDED]
            ex_pc_P          <= 32'b0; ex_instr_P       <= 32'b0;   // [ADDED]
            mem_pc_P         <= 32'b0; mem_instr_P      <= 32'b0;   // [ADDED]
            
            PC_WB_sim        <= 32'b0; Inst_WB_sim      <= 32'b0;   // [ADDED]
            valid_WB_sim     <= 1'b0;  MemWrite_WB_sim  <= 1'b0;    // [ADDED]
            MemAddr_WB_sim   <= 32'b0; MemWData_WB_sim  <= 32'b0;   // [ADDED]
            CSR_We_WB_sim    <= 1'b0;  CSR_Addr_WB_sim  <= 12'b0;   // [ADDED]
            CSR_WData_WB_sim <= 32'b0;                              // [ADDED]
        end else begin                                              // [ADDED]
            // IF to ID stage
            if (!stall_ID) begin                                    // [ADDED]
                if (flush_ID) begin                                 // [ADDED]
                    id_pc_P    <= 32'b0;                            // [ADDED]
                    id_instr_P <= 32'b0;                            // [ADDED]
                end else begin                                      // [ADDED]
                    id_pc_P    <= PC_IF;                            // [ADDED]
                    id_instr_P <= instr_IF;                         // [ADDED]
                end                                                 // [ADDED]
            end                                                     // [ADDED]

            // ID to EXE stage
            if (!stall_EXE) begin                                   // [ADDED]
                if (flush_EXE) begin                                // [ADDED]
                    ex_pc_P    <= 32'b0;                            // [ADDED]
                    ex_instr_P <= 32'b0;                            // [ADDED]
                end else begin                                      // [ADDED]
                    ex_pc_P    <= id_pc_P;                          // [ADDED]
                    ex_instr_P <= id_instr_P;                       // [ADDED]
                end                                                 // [ADDED]
            end                                                     // [ADDED]

            // EXE to MEM stage
            if (!stall_MEM) begin                                   // [ADDED]
                if (flush_MEM) begin                                // [ADDED]
                    mem_pc_P    <= 32'b0;                           // [ADDED]
                    mem_instr_P <= 32'b0;                           // [ADDED]
                end else begin                                      // [ADDED]
                    mem_pc_P    <= ex_pc_P;                         // [ADDED]
                    mem_instr_P <= ex_instr_P;                      // [ADDED]
                end                                                 // [ADDED]
            end                                                     // [ADDED]
            
            // MEM to WB stage (Final collection for Print Module)
            if (!stall_WB) begin                                    // [ADDED]
                PC_WB_sim        <= mem_pc_P;                       // [ADDED]
                Inst_WB_sim      <= mem_instr_P;                    // [ADDED]
                valid_WB_sim     <= (mem_instr_P != 32'b0);         // [ADDED]

                MemWrite_WB_sim  <= mem_write_MEM;                  // [ADDED]
                MemAddr_WB_sim   <= calc_result_MEM;                // [ADDED]
                MemWData_WB_sim  <= write_data_MEM;                 // [ADDED]

                CSR_We_WB_sim    <= CSR_write_MEM;                  // [ADDED]
                CSR_Addr_WB_sim  <= CSR_addr_MEM;                   // [ADDED]
                CSR_WData_WB_sim <= CSR_write_data_MEM;             // [ADDED]
            end                                                     // [ADDED]
        end                                                         // [ADDED]
    end                                                             // [ADDED]
`endif


     // IF Stage:
     hp_riscv__IF_stage #(`INST_MEM_SIZE) 
                        IF_stage (.clk(clk), .rst(rst), .JALR_mux_out_EXE(JALR_mux_out_EXE),
                                  .stall_IF(stall_IF), .PC_src_EXE(PC_src_EXE), 
                                  .instr_IF(instr_IF), .PC_IF(PC_IF), 
                                  .PC_plus4_IF(PC_plus4_IF),
                                  // Added after exception extension
                                  .priv_mode(priv_mode_EXE), .routine_src(trap_routine_src), .routine_PC(trap_routine_PC), 
                                  .instr_acc_fault_IF(instr_acc_fault_IF), .instr_misalligned_IF(instr_misalligned_IF));
    
    // ID Stage Reg:
    register_ld_sync_clr #(98) ID_stage_reg (.clk(clk), .rst(rst), .clr(flush_ID), .load(~stall_ID),
                                                .Q_in({instr_IF, PC_IF, PC_plus4_IF, instr_acc_fault_IF, instr_misalligned_IF}),
                                                .Q_out({instr_ID, PC_ID, PC_plus4_ID, instr_acc_fault_ID, instr_misalligned_ID}));

    // ID Stage
    hp_riscv__ID_stage ID_stage (.clk(clk), .rst(rst), .instr_ID(instr_ID), .reg_write_WB(reg_write_WB), 
                           .result_WB(result_WB), .reg_write_ID(reg_write_ID), .PC_update_ID(PC_update_ID),
                           .branch_ID(branch_ID), .slt_ID(slt_ID), .srcU_ID(srcU_ID), 
                           .mem_write_ID(mem_write_ID), .JAL_src_ID(JAL_src_ID), .ALU_srcA_ID(ALU_srcA_ID), 
                           .ALU_srcB_ID(ALU_srcB_ID), .result_src_ID(result_src_ID), .RD1_ID(RD1_ID), .RD2_ID(RD2_ID),
                           .imm_ext_ID(imm_ext_ID), .func3_ID(func3_ID), .ALU_control_ID(ALU_control_ID),
                           .rs1_ID(rs1_ID), .rs2_ID(rs2_ID), .rd_ID(rd_ID), .rd_WB(rd_WB), .CSR_addr_ID(CSR_addr_ID),
                           .CSR_write_ID(CSR_write_ID), .CSR_sel_ID(CSR_sel_ID),
                           // Added after exception extension
                           .mem_read_ID(mem_read_ID), .priv_mode(priv_mode_EXE), .ret_mode_ID(ret_mode_ID), .xret_ID(xRet_ID), .illegal_instr_ID(illegal_instr_ID),
                           .MD_op_ID(MD_op_ID));

    // EXE Stage Reg:
    register_ld_sync_clr #(216) EXE_stage_reg (.clk(clk), .rst(rst), .clr(flush_EXE), .load(~stall_EXE),
                                             .Q_in({reg_write_ID, result_src_ID, PC_update_ID,
                                                  branch_ID, slt_ID, srcU_ID, mem_write_ID, 
                                                  JAL_src_ID, ALU_srcA_ID, ALU_srcB_ID, RD1_ID, RD2_ID, 
                                                  PC_ID, imm_ext_ID, func3_ID, rs1_ID, 
                                                  rs2_ID, rd_ID, PC_plus4_ID, ALU_control_ID,
                                                  CSR_addr_ID, CSR_write_ID, CSR_sel_ID,
                                                  instr_acc_fault_ID, instr_misalligned_ID, mem_read_ID, xRet_ID, illegal_instr_ID, ret_mode_ID, MD_op_ID}),
                                             .Q_out({reg_write_EXE, result_src_EXE, PC_update_EXE,
                                                  branch_EXE, slt_EXE, srcU_EXE, mem_write_EXE, 
                                                  JAL_src_EXE, ALU_srcA_EXE, ALU_srcB_EXE, RD1_EXE, RD2_EXE, 
                                                  PC_EXE, imm_ext_EXE, func3_EXE, rs1_EXE, 
                                                  rs2_EXE, rd_EXE, PC_plus4_EXE, ALU_control_EXE,
                                                  CSR_addr_EXE, CSR_write_EXE, CSR_sel_EXE,
                                                  instr_acc_fault_EXE, instr_misalligned_EXE, mem_read_EXE, xRet_EXE, illegal_instr_EXE, ret_mode_EXE, MD_op_EXE}));
     // EXE Stage:
     hp_riscv__EXE_stage EXE_stage(.clk(clk), .rst(rst), .reg_write_EXE(reg_write_EXE), .result_src_EXE(result_src_EXE), 
                                   .forwardA_EXE(forwardA_EXE), .forwardB_EXE(forwardB_EXE), .forward_CSR_EXE(forward_CSR_EXE), 
                                   .PC_update_EXE(PC_update_EXE), .branch_EXE(branch_EXE), 
                                   .slt_EXE(slt_EXE), .mem_write_EXE(mem_write_EXE), 
                                   .srcU_EXE(srcU_EXE), .JAL_src_EXE(JAL_src_EXE), 
                                   .ALU_srcA_EXE(ALU_srcA_EXE), .ALU_srcB_EXE(ALU_srcB_EXE), 
                                   .ALU_control_EXE(ALU_control_EXE), 
                                   .CSR_write_data_WB(CSR_write_data_WB),
                                   .RD1_EXE(RD1_EXE), .RD2_EXE(RD2_EXE), 
                                   .result_WB(result_WB), .calc_result_MEM(calc_result_MEM), 
                                   .PC_EXE(PC_EXE), .imm_ext_EXE(imm_ext_EXE), 
                                   .func3_EXE(func3_EXE), .PC_src_EXE(PC_src_EXE), 
                                   .calc_result_EXE(calc_result_EXE), .write_data_EXE(write_data_EXE), 
                                   .JALR_mux_out_EXE(JALR_mux_out_EXE), .CSR_addr_EXE(CSR_addr_EXE), .CSR_addr_WB(CSR_addr_WB),
                                   .CSR_write_WB(CSR_write_WB), .CSR_sel_EXE(CSR_sel_EXE), .CSR_write_data_EXE(CSR_write_data_EXE),
                                   .CSR_write_data_MEM(CSR_write_data_MEM),
                                   // Added after exception extension:
                                   .priv_mode_EXE(priv_mode_EXE), .CSR_trap_write_EXE(CSR_trap_write), .CSR_trap_data_EXE(CSR_trap_data), 
                                   .CSR_write_sel_EXE(trap_write_sel), .CSR_read_sel_EXE(trap_read_sel), .CSR_read_data_EXE(CSR_read_data_EXE),
                                   // M Extension:
                                   .MD_op_EXE(MD_op_EXE), .MD_stall_EXE(MD_stall_EXE));
     
     // MEM Stage Reg:
     register_ld_sync_clr #(192) MEM_stage_reg(.clk(clk), .rst(rst), .clr(flush_MEM), .load(~stall_MEM),
                                                    .Q_in({reg_write_EXE, result_src_EXE, mem_write_EXE,
                                                           calc_result_EXE, write_data_EXE, func3_EXE, 
                                                           rd_EXE, PC_plus4_EXE, CSR_write_EXE, CSR_addr_EXE, CSR_write_data_EXE, 
                                                           instr_acc_fault_EXE, instr_misalligned_EXE, mem_read_EXE, xRet_EXE, illegal_instr_EXE, ret_mode_EXE, PC_EXE}),
                                                    .Q_out({reg_write_MEM, result_src_MEM, mem_write_MEM,
                                                           calc_result_MEM, write_data_MEM, func3_MEM, 
                                                           rd_MEM, PC_plus4_MEM, CSR_write_MEM, CSR_addr_MEM, CSR_write_data_MEM,
                                                           instr_acc_fault_MEM, instr_misalligned_MEM, mem_read_MEM, xRet_MEM, illegal_instr_MEM, ret_mode_MEM, PC_MEM}));
     // MEM Stage:
     hp_riscv__MEM_stage #(`MEM_SIZE) MEM_stage(
         .clk(clk), .rst(rst), 
         .mem_write_MEM(mem_write_MEM), .calc_result_MEM(calc_result_MEM),
         .write_data_MEM(write_data_MEM), .func3_MEM(func3_MEM), 
         .load_data_MEM(load_data_MEM),
         .xRet_MEM(xRet_MEM), .ret_mode_MEM(ret_mode_MEM), .mem_read_MEM(mem_read_MEM), 
         .CSR_write_MEM(CSR_write_MEM), .reg_write_MEM(reg_write_MEM), .illegal_instr_MEM(illegal_instr_MEM),
         .instr_acc_fault_MEM(instr_acc_fault_MEM), .misaligned_intr_MEM(instr_misalligned_MEM), .priv_mode(priv_mode_EXE),
         .reg_write_enable_MEM(reg_write_en_MEM), .CSR_write_enable_MEM(CSR_write_en_MEM), .trap_handler_start_MEM(trap_handler_start_MEM), 
         .trap_handler_cause_MEM(trap_handler_cause_MEM), .trap_handler_mode_MEM(trap_handler_mode_MEM)
     );
     
     // WB Stage Reg:
     register_ld #(149)  WB_stage_reg(.clk(clk), .rst(rst), .load(~stall_WB),
                                .Q_in({reg_write_en_MEM, result_src_MEM, calc_result_MEM, load_data_MEM, rd_MEM,
                                 PC_plus4_MEM, CSR_write_en_MEM, CSR_addr_MEM, CSR_write_data_MEM}), 
                                .Q_out({reg_write_WB, result_src_WB, calc_result_WB, load_data_WB, rd_WB,
                                 PC_plus4_WB, CSR_write_WB, CSR_addr_WB, CSR_write_data_WB}));
     
     // WB Stage:
     hp_riscv__WB_stage WB_stage(
         .calc_result_WB(calc_result_WB), 
         .load_data_WB(load_data_WB), 
         .PC_plus4_WB(PC_plus4_WB),
         .result_src_WB(result_src_WB), 
         .result_WB(result_WB)
     `ifdef SIMULATION
         ,
         .clk(clk),                                   // [ADDED]
         .reset(rst),                                 // [ADDED]
         .PC_WB(PC_WB_sim),                           // [ADDED]
         .Inst_WB(Inst_WB_sim),                       // [ADDED]
         .valid_WB(valid_WB_sim),                     // [ADDED]
         .RegWrite_WB(reg_write_WB),                  // [ADDED]
         .W_Addr_WB(rd_WB),                           // [ADDED]
         .MemWrite_WB(MemWrite_WB_sim),               // [ADDED]
         .MemAddr_WB(MemAddr_WB_sim),                 // [ADDED]
         .MemWData_WB(MemWData_WB_sim),               // [ADDED]
         .CSR_We_WB(CSR_We_WB_sim),                   // [ADDED]
         .CSR_Addr_WB(CSR_Addr_WB_sim),               // [ADDED]
         .CSR_WData_WB(CSR_WData_WB_sim)              // [ADDED]
     `endif
     );


     // Hazard Unit:
     hp_riscv__hazard_unit hazard_unit(.rs1_ID(rs1_ID), .rs2_ID(rs2_ID), 
                                       .rs1_EXE(rs1_EXE), .rs2_EXE(rs2_EXE), 
                                       .rd_EXE(rd_EXE), .result_src_EXE(result_src_EXE), 
                                       .rd_MEM(rd_MEM), .reg_write_MEM(reg_write_MEM), .CSR_write_MEM(CSR_write_MEM), 
                                       .rd_WB(rd_WB), .reg_write_WB(reg_write_WB),
                                       .CSR_addr_EXE(CSR_addr_EXE), .CSR_addr_MEM(CSR_addr_MEM), 
                                       .PC_src_EXE(PC_src_EXE), .stall_IF(hazard_stall_IF), 
                                       .stall_ID(hazard_stall_ID), .flush_ID(hazard_flush_ID),
                                       .flush_EXE(hazard_flush_EXE), 
                                       .forwardA_EXE(forwardA_EXE), .forwardB_EXE(forwardB_EXE), .forward_CSR_EXE(forward_CSR_EXE));

     // Trap Handler:
     hp_riscv__trap_handler trap_handler(.clk(clk), .rst(rst), .start(trap_handler_start_MEM), .cause(trap_handler_cause_MEM), 
                                         .trap_mode(trap_handler_mode_MEM), .priv_mode(priv_mode_EXE), .PC(PC_MEM), .PC_plus4(PC_plus4_MEM),
                                         .CSR_read_data(CSR_read_data_EXE), .trap_flush(trap_flush), .trap_stall(trap_stall), 
                                         .routine_PC(trap_routine_PC), .routine_src(trap_routine_src), .read_sel(trap_read_sel), .write_sel(trap_write_sel),
                                         .CSR_trap_write(CSR_trap_write), .CSR_trap_data(CSR_trap_data));

     // Flush/Clear Generation:
     assign stall_IF = hazard_stall_IF | trap_stall | MD_stall_EXE;
     assign stall_ID = hazard_stall_ID | trap_stall | MD_stall_EXE;
     assign stall_EXE = trap_stall | MD_stall_EXE;
     assign stall_MEM = trap_stall | MD_stall_EXE;
     assign stall_WB = MD_stall_EXE;
     assign flush_ID = hazard_flush_ID | trap_flush;
     assign flush_EXE = hazard_flush_EXE | trap_flush;
     assign flush_MEM = trap_flush;
     
endmodule
*/

//-----------------------------------------------------------------------------
//-- 
//-- Project:     HP_RISC-V (High-Performance RISC-V)
//-- 
//-- Implemented by:  Saeed Safari, Alireza Saghaeian, Mohammad Amin Alinejad, Sadra Ghavami
//--          High-Performance Embedded Architecture Lab. (HiPEAL), 
//--          ECE School, College of Engineering, 
//--          University of Tehran
//--  
//-- Last update:   Aug 18, 2024
//--
//-----------------------------------------------------------------------------
//-- 
//-- module name:   hp_riscv__RV32IM_pipelined
//-- inputs:      clk, rst
//--
//-- Desrciption:   This module implements the whole RiscV pipelined processor
//--      
//-----------------------------------------------------------------------------
`define MEM_SIZE 20000
`define INST_MEM_SIZE 10000
`define DATA_SIZE 96//32

module hp_riscv__RV32IM_pipelined(clk, rst);
    input clk, rst;
    
    // IF Stage Wires:
    wire instr_acc_fault_IF, instr_misalligned_IF;
    wire [31:0] instr_IF, PC_IF, PC_plus4_IF;

    // ID Stage Wires:
    wire reg_write_ID, PC_update_ID,
         branch_ID, slt_ID, srcU_ID, 
         mem_write_ID, JAL_src_ID, ALU_srcA_ID,
         CSR_write_ID, CSR_sel_ID, 
         instr_acc_fault_ID, instr_misalligned_ID, mem_read_ID, xRet_ID, illegal_instr_ID, MD_op_ID;
    wire [1:0] result_src_ID, ALU_srcB_ID, ret_mode_ID;
    wire [2:0] func3_ID;
    wire [3:0] ALU_control_ID;
    wire [4:0] rs1_ID, rs2_ID, rd_ID;
    wire [11:0] CSR_addr_ID;
    wire [31:0] RD1_ID, RD2_ID, imm_ext_ID,
                instr_ID, PC_ID, PC_plus4_ID;

    // EXE Stage Wires:
    wire reg_write_EXE, PC_update_EXE,
         branch_EXE, slt_EXE, srcU_EXE, 
         mem_write_EXE, JAL_src_EXE, ALU_srcA_EXE,
         PC_src_EXE, CSR_write_EXE, CSR_sel_EXE,
         instr_acc_fault_EXE, instr_misalligned_EXE, mem_read_EXE, xRet_EXE, illegal_instr_EXE,
         MD_op_EXE, MD_stall_EXE;
    wire [1:0] result_src_EXE, ALU_srcB_EXE, 
                priv_mode_EXE, ret_mode_EXE;
    wire [2:0] func3_EXE;
    wire [3:0] ALU_control_EXE;
    wire [4:0] rs1_EXE, rs2_EXE, rd_EXE;
    wire [11:0] CSR_addr_EXE;
    wire [31:0] RD1_EXE, RD2_EXE, imm_ext_EXE,
                PC_EXE, PC_plus4_EXE,
                JALR_mux_out_EXE, calc_result_EXE,
                write_data_EXE, CSR_write_data_EXE,
                CSR_read_data_EXE;

    // Mem Stage Wires:
    wire reg_write_MEM, mem_write_MEM, CSR_write_MEM,
         reg_write_en_MEM, CSR_write_en_MEM,
         instr_acc_fault_MEM, instr_misalligned_MEM, mem_read_MEM, xRet_MEM, illegal_instr_MEM,
         trap_handler_start_MEM;
    wire [1:0] result_src_MEM, ret_mode_MEM;
    wire [2:0] func3_MEM, trap_handler_mode_MEM;
    wire [3:0] trap_handler_cause_MEM; // changed to 4 bit
    wire [4:0] rd_MEM;
    wire [11:0] CSR_addr_MEM;
    wire [31:0] calc_result_MEM, write_data_MEM, PC_plus4_MEM,
                load_data_MEM, CSR_write_data_MEM, PC_MEM;

    // WB Stage Wires:
    wire reg_write_WB, CSR_write_WB;
    wire [1:0] result_src_WB;
    wire [4:0] rd_WB;
    wire [11:0] CSR_addr_WB;
    wire [31:0] result_WB, PC_plus4_WB, calc_result_WB, load_data_WB, CSR_write_data_WB;

    // Hazard Unit Wires:
    wire hazard_stall_IF, hazard_stall_ID, hazard_flush_ID, hazard_flush_EXE;
    wire forward_CSR_EXE;
    wire [1:0] forwardA_EXE, forwardB_EXE;

    // Trap Handler Wires:
    wire trap_routine_src, trap_flush, trap_stall, CSR_trap_write;
    wire [3:0] trap_read_sel, trap_write_sel;
    wire [31:0] trap_routine_PC, CSR_trap_data;

    // Stage Clear/Stall:
    wire stall_IF, stall_ID, stall_EXE, stall_MEM, stall_WB,
         flush_ID, flush_EXE, flush_MEM;


// =========================================================
// Simulation Signals Pipelining for WB Print Module
// =========================================================
`ifdef SIMULATION
    reg [31:0] PC_WB_sim;            // [ADDED]
    reg [31:0] Inst_WB_sim;          // [ADDED]
    reg        valid_WB_sim;         // [ADDED]

    reg        MemWrite_WB_sim;      // [ADDED]
    reg [31:0] MemAddr_WB_sim;       // [ADDED]
    reg [31:0] MemWData_WB_sim;      // [ADDED]

    reg        CSR_We_WB_sim;        // [ADDED]
    reg [11:0] CSR_Addr_WB_sim;      // [ADDED]
    reg [31:0] CSR_WData_WB_sim;     // [ADDED]

    // Instruction Tracking Pipeline
    reg [31:0] id_pc_P, id_instr_P;  // [ADDED]
    reg [31:0] ex_pc_P, ex_instr_P;  // [ADDED]
    reg [31:0] mem_pc_P, mem_instr_P;// [ADDED]

    always @(posedge clk) begin      // [ADDED]
        if (rst) begin               // [ADDED]
            id_pc_P          <= 32'b0; id_instr_P       <= 32'b0;   // [ADDED]
            ex_pc_P          <= 32'b0; ex_instr_P       <= 32'b0;   // [ADDED]
            mem_pc_P         <= 32'b0; mem_instr_P      <= 32'b0;   // [ADDED]
            
            PC_WB_sim        <= 32'b0; Inst_WB_sim      <= 32'b0;   // [ADDED]
            valid_WB_sim     <= 1'b0;  MemWrite_WB_sim  <= 1'b0;    // [ADDED]
            MemAddr_WB_sim   <= 32'b0; MemWData_WB_sim  <= 32'b0;   // [ADDED]
            CSR_We_WB_sim    <= 1'b0;  CSR_Addr_WB_sim  <= 12'b0;   // [ADDED]
            CSR_WData_WB_sim <= 32'b0;                              // [ADDED]
        end else begin                                              // [ADDED]
            // IF to ID stage
            if (!stall_ID) begin                                    // [ADDED]
                if (flush_ID) begin                                 // [ADDED]
                    id_pc_P    <= 32'b0;                            // [ADDED]
                    id_instr_P <= 32'b0;                            // [ADDED]
                end else begin                                      // [ADDED]
                    id_pc_P    <= PC_IF;                            // [ADDED]
                    id_instr_P <= instr_IF;                         // [ADDED]
                end                                                 // [ADDED]
            end                                                     // [ADDED]

            // ID to EXE stage
            if (!stall_EXE) begin                                   // [ADDED]
                if (flush_EXE) begin                                // [ADDED]
                    ex_pc_P    <= 32'b0;                            // [ADDED]
                    ex_instr_P <= 32'b0;                            // [ADDED]
                end else begin                                      // [ADDED]
                    ex_pc_P    <= id_pc_P;                          // [ADDED]
                    ex_instr_P <= id_instr_P;                       // [ADDED]
                end                                                 // [ADDED]
            end                                                     // [ADDED]

            // EXE to MEM stage
            if (!stall_MEM) begin                                   // [ADDED]
                if (flush_MEM) begin                                // [ADDED]
                    mem_pc_P    <= 32'b0;                           // [ADDED]
                    mem_instr_P <= 32'b0;                           // [ADDED]
                end else begin                                      // [ADDED]
                    mem_pc_P    <= ex_pc_P;                         // [ADDED]
                    mem_instr_P <= ex_instr_P;                      // [ADDED]
                end                                                 // [ADDED]
            end                                                     // [ADDED]
            
            // MEM to WB stage (Final collection for Print Module)
            if (!stall_WB) begin                                    // [ADDED]
                PC_WB_sim        <= mem_pc_P;                       // [ADDED]
                Inst_WB_sim      <= mem_instr_P;                    // [ADDED]
                valid_WB_sim     <= (mem_instr_P != 32'b0);         // [ADDED]

                MemWrite_WB_sim  <= mem_write_MEM;                  // [ADDED]
                MemAddr_WB_sim   <= calc_result_MEM;                // [ADDED]
                MemWData_WB_sim  <= write_data_MEM;                 // [ADDED]

                CSR_We_WB_sim    <= CSR_write_MEM;                  // [ADDED]
                CSR_Addr_WB_sim  <= CSR_addr_MEM;                   // [ADDED]
                CSR_WData_WB_sim <= CSR_write_data_MEM;             // [ADDED]
            end                                                     // [ADDED]
        end                                                         // [ADDED]
    end                                                             // [ADDED]
`endif


     // IF Stage:
     hp_riscv__IF_stage #(`INST_MEM_SIZE) 
                        IF_stage (.clk(clk), .rst(rst), .JALR_mux_out_EXE(JALR_mux_out_EXE),
                                  .stall_IF(stall_IF), .PC_src_EXE(PC_src_EXE), 
                                  .instr_IF(instr_IF), .PC_IF(PC_IF), 
                                  .PC_plus4_IF(PC_plus4_IF),
                                  // Added after exception extension
                                  .priv_mode(priv_mode_EXE), .routine_src(trap_routine_src), .routine_PC(trap_routine_PC), 
                                  .instr_acc_fault_IF(instr_acc_fault_IF), .instr_misalligned_IF(instr_misalligned_IF));
    
    // ID Stage Reg:
    register_ld_sync_clr #(98) ID_stage_reg (.clk(clk), .rst(rst), .clr(flush_ID), .load(~stall_ID),
                                                .Q_in({instr_IF, PC_IF, PC_plus4_IF, instr_acc_fault_IF, instr_misalligned_IF}),
                                                .Q_out({instr_ID, PC_ID, PC_plus4_ID, instr_acc_fault_ID, instr_misalligned_ID}));

    // ID Stage
    hp_riscv__ID_stage ID_stage (.clk(clk), .rst(rst), .instr_ID(instr_ID), .reg_write_WB(reg_write_WB), 
                           .result_WB(result_WB), .reg_write_ID(reg_write_ID), .PC_update_ID(PC_update_ID),
                           .branch_ID(branch_ID), .slt_ID(slt_ID), .srcU_ID(srcU_ID), 
                           .mem_write_ID(mem_write_ID), .JAL_src_ID(JAL_src_ID), .ALU_srcA_ID(ALU_srcA_ID), 
                           .ALU_srcB_ID(ALU_srcB_ID), .result_src_ID(result_src_ID), .RD1_ID(RD1_ID), .RD2_ID(RD2_ID),
                           .imm_ext_ID(imm_ext_ID), .func3_ID(func3_ID), .ALU_control_ID(ALU_control_ID),
                           .rs1_ID(rs1_ID), .rs2_ID(rs2_ID), .rd_ID(rd_ID), .rd_WB(rd_WB), .CSR_addr_ID(CSR_addr_ID),
                           .CSR_write_ID(CSR_write_ID), .CSR_sel_ID(CSR_sel_ID),
                           // Added after exception extension
                           .mem_read_ID(mem_read_ID), .priv_mode(priv_mode_EXE), .ret_mode_ID(ret_mode_ID), .xret_ID(xRet_ID), .illegal_instr_ID(illegal_instr_ID),
                           .MD_op_ID(MD_op_ID));

    // EXE Stage Reg:
    register_ld_sync_clr #(216) EXE_stage_reg (.clk(clk), .rst(rst), .clr(flush_EXE), .load(~stall_EXE),
                                             .Q_in({reg_write_ID, result_src_ID, PC_update_ID,
                                                  branch_ID, slt_ID, srcU_ID, mem_write_ID, 
                                                  JAL_src_ID, ALU_srcA_ID, ALU_srcB_ID, RD1_ID, RD2_ID, 
                                                  PC_ID, imm_ext_ID, func3_ID, rs1_ID, 
                                                  rs2_ID, rd_ID, PC_plus4_ID, ALU_control_ID,
                                                  CSR_addr_ID, CSR_write_ID, CSR_sel_ID,
                                                  instr_acc_fault_ID, instr_misalligned_ID, mem_read_ID, xRet_ID, illegal_instr_ID, ret_mode_ID, MD_op_ID}),
                                             .Q_out({reg_write_EXE, result_src_EXE, PC_update_EXE,
                                                  branch_EXE, slt_EXE, srcU_EXE, mem_write_EXE, 
                                                  JAL_src_EXE, ALU_srcA_EXE, ALU_srcB_EXE, RD1_EXE, RD2_EXE, 
                                                  PC_EXE, imm_ext_EXE, func3_EXE, rs1_EXE, 
                                                  rs2_EXE, rd_EXE, PC_plus4_EXE, ALU_control_EXE,
                                                  CSR_addr_EXE, CSR_write_EXE, CSR_sel_EXE,
                                                  instr_acc_fault_EXE, instr_misalligned_EXE, mem_read_EXE, xRet_EXE, illegal_instr_EXE, ret_mode_EXE, MD_op_EXE}));
     // EXE Stage:
     hp_riscv__EXE_stage EXE_stage(.clk(clk), .rst(rst), .reg_write_EXE(reg_write_EXE), .result_src_EXE(result_src_EXE), 
                                   .forwardA_EXE(forwardA_EXE), .forwardB_EXE(forwardB_EXE), .forward_CSR_EXE(forward_CSR_EXE), 
                                   .PC_update_EXE(PC_update_EXE), .branch_EXE(branch_EXE), 
                                   .slt_EXE(slt_EXE), .mem_write_EXE(mem_write_EXE), 
                                   .srcU_EXE(srcU_EXE), .JAL_src_EXE(JAL_src_EXE), 
                                   .ALU_srcA_EXE(ALU_srcA_EXE), .ALU_srcB_EXE(ALU_srcB_EXE), 
                                   .ALU_control_EXE(ALU_control_EXE), 
                                   .CSR_write_data_WB(CSR_write_data_WB),
                                   .RD1_EXE(RD1_EXE), .RD2_EXE(RD2_EXE), 
                                   .result_WB(result_WB), .calc_result_MEM(calc_result_MEM), 
                                   .PC_EXE(PC_EXE), .imm_ext_EXE(imm_ext_EXE), 
                                   .func3_EXE(func3_EXE), .PC_src_EXE(PC_src_EXE), 
                                   .calc_result_EXE(calc_result_EXE), .write_data_EXE(write_data_EXE), 
                                   .JALR_mux_out_EXE(JALR_mux_out_EXE), .CSR_addr_EXE(CSR_addr_EXE), .CSR_addr_WB(CSR_addr_WB),
                                   .CSR_write_WB(CSR_write_WB), .CSR_sel_EXE(CSR_sel_EXE), .CSR_write_data_EXE(CSR_write_data_EXE),
                                   .CSR_write_data_MEM(CSR_write_data_MEM),
                                   // Added after exception extension:
                                   .priv_mode_EXE(priv_mode_EXE), .CSR_trap_write_EXE(CSR_trap_write), .CSR_trap_data_EXE(CSR_trap_data), 
                                   .CSR_write_sel_EXE(trap_write_sel), .CSR_read_sel_EXE(trap_read_sel), .CSR_read_data_EXE(CSR_read_data_EXE),
                                   // M Extension:
                                   .MD_op_EXE(MD_op_EXE), .MD_stall_EXE(MD_stall_EXE),/*Added->*/.rs1_EXE(rs1_EXE));
     
     // MEM Stage Reg:
     register_ld_sync_clr #(192) MEM_stage_reg(.clk(clk), .rst(rst), .clr(flush_MEM), .load(~stall_MEM),
                                                    .Q_in({reg_write_EXE, result_src_EXE, mem_write_EXE,
                                                           calc_result_EXE, write_data_EXE, func3_EXE, 
                                                           rd_EXE, PC_plus4_EXE, CSR_write_EXE, CSR_addr_EXE, CSR_write_data_EXE, 
                                                           instr_acc_fault_EXE, instr_misalligned_EXE, mem_read_EXE, xRet_EXE, illegal_instr_EXE, ret_mode_EXE, PC_EXE}),
                                                    .Q_out({reg_write_MEM, result_src_MEM, mem_write_MEM,
                                                           calc_result_MEM, write_data_MEM, func3_MEM, 
                                                           rd_MEM, PC_plus4_MEM, CSR_write_MEM, CSR_addr_MEM, CSR_write_data_MEM,
                                                           instr_acc_fault_MEM, instr_misalligned_MEM, mem_read_MEM, xRet_MEM, illegal_instr_MEM, ret_mode_MEM, PC_MEM}));
     // MEM Stage:
     hp_riscv__MEM_stage #(`MEM_SIZE) MEM_stage(
         .clk(clk), .rst(rst), 
         .mem_write_MEM(mem_write_MEM), .calc_result_MEM(calc_result_MEM),
         .write_data_MEM(write_data_MEM), .func3_MEM(func3_MEM), 
         .load_data_MEM(load_data_MEM),
         .xRet_MEM(xRet_MEM), .ret_mode_MEM(ret_mode_MEM), .mem_read_MEM(mem_read_MEM), 
         .CSR_write_MEM(CSR_write_MEM), .reg_write_MEM(reg_write_MEM), .illegal_instr_MEM(illegal_instr_MEM),
         .instr_acc_fault_MEM(instr_acc_fault_MEM), .misaligned_intr_MEM(instr_misalligned_MEM), .priv_mode(priv_mode_EXE),
         .reg_write_enable_MEM(reg_write_en_MEM), .CSR_write_enable_MEM(CSR_write_en_MEM), .trap_handler_start_MEM(trap_handler_start_MEM), 
         .trap_handler_cause_MEM(trap_handler_cause_MEM), .trap_handler_mode_MEM(trap_handler_mode_MEM)
     );
     
     // WB Stage Reg:
     register_ld #(149)  WB_stage_reg(.clk(clk), .rst(rst), .load(~stall_WB),
                                .Q_in({reg_write_en_MEM, result_src_MEM, calc_result_MEM, load_data_MEM, rd_MEM,
                                 PC_plus4_MEM, CSR_write_en_MEM, CSR_addr_MEM, CSR_write_data_MEM}), 
                                .Q_out({reg_write_WB, result_src_WB, calc_result_WB, load_data_WB, rd_WB,
                                 PC_plus4_WB, CSR_write_WB, CSR_addr_WB, CSR_write_data_WB}));
     
     // WB Stage:
     hp_riscv__WB_stage WB_stage(
         .calc_result_WB(calc_result_WB), 
         .load_data_WB(load_data_WB), 
         .PC_plus4_WB(PC_plus4_WB),
         .result_src_WB(result_src_WB), 
         .result_WB(result_WB)
     `ifdef SIMULATION
         ,
         .clk(clk),                                   // [ADDED]
         .reset(rst),                                 // [ADDED]
         .PC_WB(PC_WB_sim),                           // [ADDED]
         .Inst_WB(Inst_WB_sim),                       // [ADDED]
         .valid_WB(valid_WB_sim),                     // [ADDED]
         .RegWrite_WB(reg_write_WB),                  // [ADDED]
         .W_Addr_WB(rd_WB),                           // [ADDED]
         .MemWrite_WB(MemWrite_WB_sim),               // [ADDED]
         .MemAddr_WB(MemAddr_WB_sim),                 // [ADDED]
         .MemWData_WB(MemWData_WB_sim),               // [ADDED]
         .CSR_We_WB(CSR_We_WB_sim),                   // [ADDED]
         .CSR_Addr_WB(CSR_Addr_WB_sim),               // [ADDED]
         .CSR_WData_WB(CSR_WData_WB_sim)              // [ADDED]
     `endif
     );


     // Hazard Unit:
     hp_riscv__hazard_unit hazard_unit(.rs1_ID(rs1_ID), .rs2_ID(rs2_ID), 
                                       .rs1_EXE(rs1_EXE), .rs2_EXE(rs2_EXE), 
                                       .rd_EXE(rd_EXE), .result_src_EXE(result_src_EXE), 
                                       .rd_MEM(rd_MEM), .reg_write_MEM(reg_write_MEM), .CSR_write_MEM(CSR_write_MEM), 
                                       .rd_WB(rd_WB), .reg_write_WB(reg_write_WB),
                                       .CSR_addr_EXE(CSR_addr_EXE), .CSR_addr_MEM(CSR_addr_MEM), 
                                       .PC_src_EXE(PC_src_EXE), .stall_IF(hazard_stall_IF), 
                                       .stall_ID(hazard_stall_ID), .flush_ID(hazard_flush_ID),
                                       .flush_EXE(hazard_flush_EXE), 
                                       .forwardA_EXE(forwardA_EXE), .forwardB_EXE(forwardB_EXE), .forward_CSR_EXE(forward_CSR_EXE));

     // Trap Handler:
     hp_riscv__trap_handler trap_handler(.clk(clk), .rst(rst), .start(trap_handler_start_MEM), .cause(trap_handler_cause_MEM), 
                                         .trap_mode(trap_handler_mode_MEM), .priv_mode(priv_mode_EXE), .PC(PC_MEM), .PC_plus4(PC_plus4_MEM),
                                         .CSR_read_data(CSR_read_data_EXE), .trap_flush(trap_flush), .trap_stall(trap_stall), 
                                         .routine_PC(trap_routine_PC), .routine_src(trap_routine_src), .read_sel(trap_read_sel), .write_sel(trap_write_sel),
                                         .CSR_trap_write(CSR_trap_write), .CSR_trap_data(CSR_trap_data));

     // Flush/Clear Generation:
     assign stall_IF = hazard_stall_IF | trap_stall | MD_stall_EXE;
     assign stall_ID = hazard_stall_ID | trap_stall | MD_stall_EXE;
     assign stall_EXE = trap_stall | MD_stall_EXE;
     assign stall_MEM = trap_stall | MD_stall_EXE;
     assign stall_WB = MD_stall_EXE;
     assign flush_ID = hazard_flush_ID | trap_flush;
     assign flush_EXE = hazard_flush_EXE | trap_flush;
     assign flush_MEM = trap_flush;
     
endmodule