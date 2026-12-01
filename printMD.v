`timescale 1ns / 1ps

`ifdef SIMULATION

module PROCprint(
  input clk,
  input reset,
  
  input [31:0] PC_WB,
  input [31:0] Inst_WB,
  input valid_WB,

  input RegWrite_WB,
  input [4:0]  W_Addr_WB,
  input [31:0] W_Data_WB,      

  input MemWrite_WB,
  input [31:0] MemAddr_WB,
  input [31:0] MemWData_WB,

  input CSR_We_WB,
  input [11:0] CSR_Addr_WB,
  input [31:0] CSR_WData_WB
);

  integer f;
  reg last_printed_valid;
  reg [31:0] last_printed_pc;

  wire [6:0] opcode = Inst_WB[6:0];
  wire [2:0] funct3 = Inst_WB[14:12];
  wire [4:0] rs1= Inst_WB[19:15];
  wire [4:0] rs2= Inst_WB[24:20];
  wire [4:0] rd = Inst_WB[11:7];

  wire signed [31:0] imm_i = {{20{Inst_WB[31]}}, Inst_WB[31:20]};
  wire signed [31:0] imm_s = {{20{Inst_WB[31]}}, Inst_WB[31:25], Inst_WB[11:7]};
  wire signed [31:0] imm_b = {{19{Inst_WB[31]}}, Inst_WB[31], Inst_WB[7], Inst_WB[30:25], Inst_WB[11:8], 1'b0};
  wire signed [31:0] imm_j = {{11{Inst_WB[31]}}, Inst_WB[31], Inst_WB[19:12], Inst_WB[20], Inst_WB[30:21], 1'b0};
  wire [19:0] imm_u = Inst_WB[31:12];

  wire is_r_type = (opcode == 7'b0110011);
  wire is_i_type = (opcode == 7'b0010011) && (Inst_WB != 32'h00000013);
  
  // changed for detecting shift
  wire is_shift_i = is_i_type && (funct3 == 3'b001 || funct3 == 3'b101);
  
  wire is_load= (opcode == 7'b0000011);
  wire is_store = (opcode == 7'b0100011);
  wire is_branch = (opcode == 7'b1100011);
  wire is_jal = (opcode == 7'b1101111);
  wire is_jalr = (opcode == 7'b1100111);
  wire is_lui = (opcode == 7'b0110111);
  wire is_auipc  = (opcode == 7'b0010111);
  wire is_csr=(opcode == 7'b1110011) && (funct3 != 3'b000);
  wire is_system = (opcode == 7'b1110011) && (funct3 == 3'b000);
  wire is_nop = (Inst_WB == 32'h00000013);

  wire actual_csr_write = is_csr && (
      (funct3 == 3'b001 || funct3 == 3'b101) || 
      ((funct3 == 3'b010 || funct3 == 3'b011 || funct3 == 3'b110 || funct3 == 3'b111) && rs1 != 5'd0)
  );

  wire is_jr = is_jalr && (rd == 5'd0) && (imm_i == 12'd0);
  wire [11:0] csr_addr_inst = Inst_WB[31:20];
  wire [4:0]  zimm = rs1;

  wire [8*10:1] instr_name;
  wire [8*4:1]  rd_name, rs1_name, rs2_name;
  wire [8*4:1]  rd_abi,  rs1_abi,  rs2_abi;

  PrintDecode decoder (
    .instr(Inst_WB),
    .instr_name(instr_name),
    .rd_name(rd_name),
    .rs1_name(rs1_name),
    .rs2_name(rs2_name),
    .rd_abi(rd_abi),
    .rs1_abi(rs1_abi),
    .rs2_abi(rs2_abi)
  );

  wire [8*4:1] rd_actual_name;
  function [8*4:1] actual_reg_to_str;
    input [4:0] reg_num;
    reg [7:0] c1, c2, c3, c4;
    begin
      c1 = "x";
      if (reg_num < 10) begin
        c2 = 8'd48 + reg_num;
        c3 = " ";
        c4 = " ";
      end else begin
        c2 = 8'd48 + (reg_num / 10);
        c3 = 8'd48 + (reg_num % 10);
        c4 = " ";
      end
      actual_reg_to_str = {c1, c2, c3, c4};
    end
  endfunction

  assign rd_actual_name = actual_reg_to_str(W_Addr_WB);

  function [8*12:1] csr_name;
    input [11:0] a;
    begin
      case (a)
        12'h300: csr_name = "mstatus";
        12'h304: csr_name = "mie";
        12'h305: csr_name = "mtvec";
        12'h340: csr_name = "mscratch";
        12'h341: csr_name = "mepc";
        12'h342: csr_name = "mcause";
        12'h301: csr_name = "misa";
        12'h344: csr_name = "mip";
        12'hF14: csr_name = "mhartid";
        12'hB00: csr_name = "mcycle";
        12'hB02: csr_name = "minstret";
        default: csr_name = "csr_0x????";
      endcase
    end
  endfunction

  initial begin
    f = $fopen("file.txt", "w");
    if (f == 0) begin
      $display("ERROR: Could not open file.txt for writing.");
      $finish;
    end
    last_printed_valid = 0;
    last_printed_pc = 0;
  end

  always @(posedge clk) begin
    if (reset) begin
      last_printed_valid <= 0;
      last_printed_pc <= 0;
    end
    else if (valid_WB && Inst_WB != 32'b0) begin
      if (!last_printed_valid || PC_WB != last_printed_pc) begin

        
        // first line
        
        if (is_nop) begin
          $fwrite(f, "core   0: 0x%08x (0x%08x) nop\n", PC_WB, Inst_WB);

        end else if (is_lui) begin
          $fwrite(f, "core   0: 0x%08x (0x%08x) lui     %0s, 0x%0x\n",
                  PC_WB, Inst_WB, rd_abi, imm_u);

        end else if (is_auipc) begin
          $fwrite(f, "core   0: 0x%08x (0x%08x) auipc   %0s, 0x%0x\n",
                  PC_WB, Inst_WB, rd_abi, imm_u);

        end else if (is_jr) begin
          $fwrite(f, "core   0: 0x%08x (0x%08x) jr      %0s\n",
                  PC_WB, Inst_WB, rs1_abi);

        end else if (is_jalr) begin
          $fwrite(f, "core   0: 0x%08x (0x%08x) jalr    %0s, %0s, %0d\n",
                  PC_WB, Inst_WB, rd_abi, rs1_abi, imm_i);

        end else if (is_branch) begin
          if (imm_b >= 0)
            $fwrite(f, "core   0: 0x%08x (0x%08x) %-7s %0s, %0s, pc + %0d\n",
                    PC_WB, Inst_WB, instr_name, rs1_abi, rs2_abi, imm_b);
          else
            $fwrite(f, "core   0: 0x%08x (0x%08x) %-7s %0s, %0s, pc - %0d\n",
                    PC_WB, Inst_WB, instr_name, rs1_abi, rs2_abi, -imm_b);

        end else if (is_jal) begin
          if (imm_j >= 0)
            $fwrite(f, "core   0: 0x%08x (0x%08x) jal     pc + 0x%0x\n",
                    PC_WB, Inst_WB, imm_j);
          else
            $fwrite(f, "core   0: 0x%08x (0x%08x) jal     pc - 0x%0x\n",
                    PC_WB, Inst_WB, -imm_j);

        end else if (is_load) begin
          $fwrite(f, "core   0: 0x%08x (0x%08x) %-7s %0s, %0d(%0s)\n",
                  PC_WB, Inst_WB, instr_name, rd_abi, imm_i, rs1_abi);

        end else if (is_store) begin
          $fwrite(f, "core   0: 0x%08x (0x%08x) %-7s %0s, %0d(%0s)\n",
                  PC_WB, Inst_WB, instr_name, rs2_abi, imm_s, rs1_abi);

        // changed for shift command
        end else if (is_shift_i) begin
          $fwrite(f, "core   0: 0x%08x (0x%08x) %-7s %0s, %0s, %0d\n",
                  PC_WB, Inst_WB, instr_name, rd_abi, rs1_abi, rs2); 

        end else if (is_i_type) begin
          $fwrite(f, "core   0: 0x%08x (0x%08x) %-7s %0s, %0s, %0d\n",
                  PC_WB, Inst_WB, instr_name, rd_abi, rs1_abi, imm_i);

        end else if (is_r_type) begin
          $fwrite(f, "core   0: 0x%08x (0x%08x) %-7s %0s, %0s, %0s\n",
                  PC_WB, Inst_WB, instr_name, rd_abi, rs1_abi, rs2_abi);

        // changed for sudo of one of cssr
        end else if (is_csr) begin
          if (funct3 == 3'b010 && rs1 == 5'd0) begin
            $fwrite(f, "core   0: 0x%08x (0x%08x) csrr    %0s, %0s\n", PC_WB, Inst_WB, rd_abi, csr_name(csr_addr_inst));
          end else if (rd == 5'd0) begin
            case (funct3)
              3'b001: $fwrite(f, "core   0: 0x%08x (0x%08x) csrw    %0s, %0s\n", PC_WB, Inst_WB, csr_name(csr_addr_inst), rs1_abi);
              3'b010: $fwrite(f, "core   0: 0x%08x (0x%08x) csrs    %0s, %0s\n", PC_WB, Inst_WB, csr_name(csr_addr_inst), rs1_abi);
              3'b011: $fwrite(f, "core   0: 0x%08x (0x%08x) csrc    %0s, %0s\n", PC_WB, Inst_WB, csr_name(csr_addr_inst), rs1_abi);
              3'b101: $fwrite(f, "core   0: 0x%08x (0x%08x) csrwi   %0s, %0d\n", PC_WB, Inst_WB, csr_name(csr_addr_inst), zimm);
              3'b110: $fwrite(f, "core   0: 0x%08x (0x%08x) csrsi   %0s, %0d\n", PC_WB, Inst_WB, csr_name(csr_addr_inst), zimm);
              3'b111: $fwrite(f, "core   0: 0x%08x (0x%08x) csrci   %0s, %0d\n", PC_WB, Inst_WB, csr_name(csr_addr_inst), zimm);
              default: $fwrite(f, "core   0: 0x%08x (0x%08x) system\n", PC_WB, Inst_WB);
            endcase
          end else if (funct3[2] == 1'b0) begin
            $fwrite(f, "core   0: 0x%08x (0x%08x) %-7s %0s, %0s, %0s\n",
                    PC_WB, Inst_WB, instr_name, rd_abi, csr_name(csr_addr_inst), rs1_abi);
          end else begin
            $fwrite(f, "core   0: 0x%08x (0x%08x) %-7s %0s, %0s, %0d\n",
                    PC_WB, Inst_WB, instr_name, rd_abi, csr_name(csr_addr_inst), zimm);
          end

        end else if (Inst_WB == 32'h10500073) begin
          $fwrite(f, "core   0: 0x%08x (0x%08x) wfi\n", PC_WB, Inst_WB);

        end else begin
          $fwrite(f, "core   0: 0x%08x (0x%08x) %0s\n",
                  PC_WB, Inst_WB, instr_name);
        end

        
        // result line
        
        if (Inst_WB == 32'h00000073) begin 
          $fwrite(f, "core   0: exception trap_machine_ecall, epc 0x%08x\n", PC_WB);

        end else if (is_branch || is_jal || is_jalr || is_nop || is_system) begin
          $fwrite(f, "core   0: 3 0x%08x (0x%08x)\n", PC_WB, Inst_WB);

        end else if (is_load && RegWrite_WB) begin
          $fwrite(f, "core   0: 3 0x%08x (0x%08x) %0s0x%08x mem 0x%08x\n",
                  PC_WB, Inst_WB, rd_actual_name, W_Data_WB, MemAddr_WB);

        end else if (MemWrite_WB) begin
          $fwrite(f, "core   0: 3 0x%08x (0x%08x) mem 0x%08x 0x%08x\n",
                  PC_WB, Inst_WB, MemAddr_WB, MemWData_WB);

        end else if (is_csr) begin
          if (W_Addr_WB != 5'd0 && actual_csr_write) begin
            $fwrite(f, "core   0: 3 0x%08x (0x%08x) %0s0x%08x c%0d_%0s 0x%08x\n",
                    PC_WB, Inst_WB, rd_actual_name, W_Data_WB, csr_addr_inst, csr_name(csr_addr_inst), CSR_WData_WB);
          end else if (W_Addr_WB != 5'd0 && !actual_csr_write) begin
            $fwrite(f, "core   0: 3 0x%08x (0x%08x) %0s0x%08x\n",
                    PC_WB, Inst_WB, rd_actual_name, W_Data_WB);
          end else if (W_Addr_WB == 5'd0 && actual_csr_write) begin
            $fwrite(f, "core   0: 3 0x%08x (0x%08x) c%0d_%0s 0x%08x\n",
                    PC_WB, Inst_WB, csr_addr_inst, csr_name(csr_addr_inst), CSR_WData_WB);
          end else begin
            $fwrite(f, "core   0: 3 0x%08x (0x%08x)\n", PC_WB, Inst_WB);
          end

        end else if (RegWrite_WB) begin
          if (W_Addr_WB != 5'd0) begin
            $fwrite(f, "core   0: 3 0x%08x (0x%08x) %0s0x%08x\n",
                    PC_WB, Inst_WB, rd_actual_name, W_Data_WB);
          end else begin
            $fwrite(f, "core   0: 3 0x%08x (0x%08x)\n", PC_WB, Inst_WB);
          end
        end

        last_printed_valid <= 1;
        last_printed_pc <= PC_WB;
      end
    end
    else begin
      last_printed_valid <= 0;
    end
  end

endmodule

`endif