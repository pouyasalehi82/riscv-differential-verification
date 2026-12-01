/* Base correct but issues
`timescale 1ns / 1ps

`ifdef SIMULATION

module PrintDecode (
    input  [31:0] instr,
    output reg [8*10:1] instr_name,    // Instruction name
    output reg [8*4:1]  rd_name,       // "xN  "
    output reg [8*4:1]  rs1_name,
    output reg [8*4:1]  rs2_name,
    output reg [8*4:1]  rd_abi,        // ABI name
    output reg [8*4:1]  rs1_abi,
    output reg [8*4:1]  rs2_abi
);

  // Instruction fields
  wire [6:0] opcode = instr[6:0];
  wire [4:0] rd     = instr[11:7];
  wire [2:0] funct3 = instr[14:12];
  wire [4:0] rs1    = instr[19:15];
  wire [4:0] rs2    = instr[24:20];
  wire [6:0] funct7 = instr[31:25];

  // xN string conversion (4 chars width)
  task reg_to_str;
    input [4:0] reg_num;
    output reg [8*4:1] reg_str;
    reg [7:0] ch1,ch2,ch3,ch4;
    begin
      ch1 = "x";
      if (reg_num < 10) begin
        ch2 = 8'd48 + reg_num;
        ch3 = " ";
        ch4 = " ";
        reg_str = {ch1, ch2, ch3, ch4};
      end else begin
        ch2 = 8'd48 + (reg_num / 10);
        ch3 = 8'd48 + (reg_num % 10);
        ch4 = " ";
        reg_str = {ch1, ch2, ch3, ch4};
      end
    end
  endtask

  // ABI register names (clean strings for %0s formatting)
  function [8*4:1] abi_name;
    input [4:0] reg_num;
    begin
      case (reg_num)
        5'd0:  abi_name = "zero";
        5'd1:  abi_name = "ra";
        5'd2:  abi_name = "sp";
        5'd3:  abi_name = "gp";
        5'd4:  abi_name = "tp";
        5'd5:  abi_name = "t0";
        5'd6:  abi_name = "t1";
        5'd7:  abi_name = "t2";
        5'd8:  abi_name = "s0";
        5'd9:  abi_name = "s1";
        5'd10: abi_name = "a0";
        5'd11: abi_name = "a1";
        5'd12: abi_name = "a2";
        5'd13: abi_name = "a3";
        5'd14: abi_name = "a4";
        5'd15: abi_name = "a5";
        5'd16: abi_name = "a6";
        5'd17: abi_name = "a7";
        5'd18: abi_name = "s2";
        5'd19: abi_name = "s3";
        5'd20: abi_name = "s4";
        5'd21: abi_name = "s5";
        5'd22: abi_name = "s6";
        5'd23: abi_name = "s7";
        5'd24: abi_name = "s8";
        5'd25: abi_name = "s9";
        5'd26: abi_name = "s10";
        5'd27: abi_name = "s11";
        5'd28: abi_name = "t3";
        5'd29: abi_name = "t4";
        5'd30: abi_name = "t5";
        5'd31: abi_name = "t6";
        default: abi_name = "unkn";
      endcase
    end
  endfunction

  always @(*) begin
    // Defaults
    instr_name = "unknown";
    rd_name    = "x0  ";
    rs1_name   = "x0  ";
    rs2_name   = "x0  ";
    rd_abi     = "zero";
    rs1_abi    = "zero";
    rs2_abi    = "zero";

    // Register strings
    reg_to_str(rd,  rd_name);
    reg_to_str(rs1, rs1_name);
    reg_to_str(rs2, rs2_name);
    rd_abi  = abi_name(rd);
    rs1_abi = abi_name(rs1);
    rs2_abi = abi_name(rs2);

    // Decode
    case (opcode)
      7'b0110011: begin
        case ({funct7, funct3})
          10'b0000000000: instr_name = "add";
          10'b0100000000: instr_name = "sub";
          10'b0000000001: instr_name = "sll";
          10'b0000000010: instr_name = "slt";
          10'b0000000011: instr_name = "sltu";
          10'b0000000100: instr_name = "xor";
          10'b0000000101: instr_name = "srl";
          10'b0100000101: instr_name = "sra";
          10'b0000000110: instr_name = "or";
          10'b0000000111: instr_name = "and";
          
          // دستورات اکستنشن M (ضرب و تقسیم)
          10'b0000001000: instr_name = "mul";
          10'b0000001001: instr_name = "mulh";    // اضافه شد
          10'b0000001010: instr_name = "mulhsu";  // اضافه شد
          10'b0000001011: instr_name = "mulhu";   // اضافه شد
          10'b0000001100: instr_name = "div";
          10'b0000001101: instr_name = "divu";    // اضافه شد
          10'b0000001110: instr_name = "rem";
          10'b0000001111: instr_name = "remu";    // اضافه شد
          default:        instr_name = "r_type";
        endcase
      end

      7'b0010011: begin
        if (instr == 32'h00000013) instr_name = "nop";
        else begin
          case (funct3)
            3'b000: instr_name = "addi";
            3'b010: instr_name = "slti";
            3'b011: instr_name = "sltiu";
            3'b100: instr_name = "xori";
            3'b110: instr_name = "ori";
            3'b111: instr_name = "andi";
            3'b001: instr_name = "slli";
            3'b101: instr_name = funct7[5] ? "srai" : "srli";
            default: instr_name = "i_type";
          endcase
        end
      end

      7'b0000011: begin
        case (funct3)
          3'b000: instr_name = "lb";
          3'b001: instr_name = "lh";
          3'b010: instr_name = "lw";
          3'b100: instr_name = "lbu";
          3'b101: instr_name = "lhu";
          default: instr_name = "load";
        endcase
      end

      7'b0100011: begin
        case (funct3)
          3'b000: instr_name = "sb";
          3'b001: instr_name = "sh";
          3'b010: instr_name = "sw";
          default: instr_name = "store";
        endcase
      end

      7'b1100011: begin
        case (funct3)
          3'b000: instr_name = "beq";
          3'b001: instr_name = "bne";
          3'b100: instr_name = "blt";
          3'b101: instr_name = "bge";
          3'b110: instr_name = "bltu";
          3'b111: instr_name = "bgeu";
          default: instr_name = "branch";
        endcase
      end

      7'b1101111: instr_name = "jal";
      7'b1100111: instr_name = "jalr";
      7'b0110111: instr_name = "lui";
      7'b0010111: instr_name = "auipc";

      7'b1110011: begin
        case (funct3)
          3'b001: instr_name = "csrrw";   
          3'b010: instr_name = "csrrs";
          3'b011: instr_name = "csrrc";
          3'b101: instr_name = "csrrwi";
          3'b110: instr_name = "csrrsi";
          3'b111: instr_name = "csrrci";
          default: instr_name = "system"; 
        endcase
      end

      default: instr_name = "unknown";
    endcase
  end
endmodule

`endif

*/

`timescale 1ns / 1ps

`ifdef SIMULATION

module PrintDecode (
    input  [31:0] instr,
    output reg [8*10:1] instr_name,    // Instruction name
    output reg [8*4:1]  rd_name,       // "xN  "
    output reg [8*4:1]  rs1_name,
    output reg [8*4:1]  rs2_name,
    output reg [8*4:1]  rd_abi,        // ABI name
    output reg [8*4:1]  rs1_abi,
    output reg [8*4:1]  rs2_abi
);

  // Instruction fields
  wire [6:0] opcode = instr[6:0];
  wire [4:0] rd = instr[11:7];
  wire [2:0] funct3 = instr[14:12];
  wire [4:0] rs1 = instr[19:15];
  wire [4:0] rs2= instr[24:20];
  wire [6:0] funct7 = instr[31:25];

  task reg_to_str;
    input [4:0] reg_num;
    output reg [8*4:1] reg_str;
    reg [7:0] ch1,ch2,ch3,ch4;
    begin
      ch1 = "x";
      if (reg_num < 10) begin
        ch2 = 8'd48 + reg_num;
        ch3 = " ";
        ch4 = " ";
        reg_str = {ch1, ch2, ch3, ch4};
      end else begin
        ch2 = 8'd48 + (reg_num / 10);
        ch3 = 8'd48 + (reg_num % 10);
        ch4 = " ";
        reg_str = {ch1, ch2, ch3, ch4};
      end
    end
  endtask

  function [8*4:1] abi_name;
    input [4:0] reg_num;
    begin
      case (reg_num)
        5'd0:  abi_name = "zero";
        5'd1:  abi_name = "ra";
        5'd2:  abi_name = "sp";
        5'd3:  abi_name = "gp";
        5'd4:  abi_name = "tp";
        5'd5:  abi_name = "t0";
        5'd6:  abi_name = "t1";
        5'd7:  abi_name = "t2";
        5'd8:  abi_name = "s0";
        5'd9:  abi_name = "s1";
        5'd10: abi_name = "a0";
        5'd11: abi_name = "a1";
        5'd12: abi_name = "a2";
        5'd13: abi_name = "a3";
        5'd14: abi_name = "a4";
        5'd15: abi_name = "a5";
        5'd16: abi_name = "a6";
        5'd17: abi_name = "a7";
        5'd18: abi_name = "s2";
        5'd19: abi_name = "s3";
        5'd20: abi_name = "s4";
        5'd21: abi_name = "s5";
        5'd22: abi_name = "s6";
        5'd23: abi_name = "s7";
        5'd24: abi_name = "s8";
        5'd25: abi_name = "s9";
        5'd26: abi_name = "s10";
        5'd27: abi_name = "s11";
        5'd28: abi_name = "t3";
        5'd29: abi_name = "t4";
        5'd30: abi_name = "t5";
        5'd31: abi_name = "t6";
        default: abi_name = "unkn";
      endcase
    end
  endfunction

  always @(*) begin
    // Defaults
    instr_name = "unknown";
    rd_name    = "x0  ";
    rs1_name   = "x0  ";
    rs2_name   = "x0  ";
    rd_abi     = "zero";
    rs1_abi    = "zero";
    rs2_abi    = "zero";

    // Register strings
    reg_to_str(rd, rd_name);
    reg_to_str(rs1, rs1_name);
    reg_to_str(rs2, rs2_name);
    rd_abi = abi_name(rd);
    rs1_abi = abi_name(rs1);
    rs2_abi = abi_name(rs2);

    // Decode
    case (opcode)
      7'b0110011: begin
        case ({funct7, funct3})
          10'b0000000000: instr_name = "add";
          10'b0100000000: instr_name = "sub";
          10'b0000000001: instr_name = "sll";
          10'b0000000010: instr_name = "slt";
          10'b0000000011: instr_name = "sltu";
          10'b0000000100: instr_name = "xor";
          10'b0000000101: instr_name = "srl";
          10'b0100000101: instr_name = "sra";
          10'b0000000110: instr_name = "or";
          10'b0000000111: instr_name = "and";
          
          10'b0000001000: instr_name = "mul";
          10'b0000001001: instr_name = "mulh";    // added
          10'b0000001010: instr_name = "mulhsu";  // added
          10'b0000001011: instr_name = "mulhu";   // added
          10'b0000001100: instr_name = "div";
          10'b0000001101: instr_name = "divu";    // added
          10'b0000001110: instr_name = "rem";
          10'b0000001111: instr_name = "remu";    // added
          default: instr_name = "r_type";
        endcase
      end

      7'b0010011: begin
        if (instr == 32'h00000013) instr_name = "nop";
        else begin
          case (funct3)
            3'b000: instr_name = "addi";
            3'b010: instr_name = "slti";
            3'b011: instr_name = "sltiu";
            3'b100: instr_name = "xori";
            3'b110: instr_name = "ori";
            3'b111: instr_name = "andi";
            3'b001: instr_name = "slli";
            3'b101: instr_name = funct7[5] ? "srai" : "srli";
            default: instr_name = "i_type";
          endcase
        end
      end

      7'b0000011: begin
        case (funct3)
          3'b000: instr_name = "lb";
          3'b001: instr_name = "lh";
          3'b010: instr_name = "lw";
          3'b100: instr_name = "lbu";
          3'b101: instr_name = "lhu";
          default: instr_name = "load";
        endcase
      end

      7'b0100011: begin
        case (funct3)
          3'b000: instr_name = "sb";
          3'b001: instr_name = "sh";
          3'b010: instr_name = "sw";
          default: instr_name = "store";
        endcase
      end

      7'b1100011: begin
        case (funct3)
          3'b000: instr_name = "beq";
          3'b001: instr_name = "bne";
          3'b100: instr_name = "blt";
          3'b101: instr_name = "bge";
          3'b110: instr_name = "bltu";
          3'b111: instr_name = "bgeu";
          default: instr_name = "branch";
        endcase
      end

      7'b1101111: instr_name = "jal";
      7'b1100111: instr_name = "jalr";
      7'b0110111: instr_name = "lui";
      7'b0010111: instr_name = "auipc";

      7'b1110011: begin
        case (funct3)
          3'b000: begin
            case (instr[31:20])
              12'h000: instr_name = "ecall";
              12'h001: instr_name = "ebreak"; //added
              12'h302: instr_name = "mret";
              12'h102: instr_name = "sret";
              12'h002: instr_name = "uret";
              default: instr_name = "system";
            endcase
          end
          3'b001: instr_name = "csrrw";   
          3'b010: instr_name = "csrrs";
          3'b011: instr_name = "csrrc";
          3'b101: instr_name = "csrrwi";
          3'b110: instr_name = "csrrsi";
          3'b111: instr_name = "csrrci";
          default: instr_name = "system"; 
        endcase
      end

      default: instr_name = "unknown";
    endcase
  end
endmodule

`endif