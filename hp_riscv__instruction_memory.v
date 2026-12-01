//-----------------------------------------------------------------------------
//-- 
//-- Project:			HP_RISC-V (High-Performance RISC-V)
//-- 
//-- Implemented by:	Saeed Safari, Sadra Ghavami, Alireza Saghaeian, Mohammad Amin Alinejad
//-- 					High-Performance Embedded Architecture Lab. (HiPEAL), 
//--					ECE School, College of Engineering, 
//--					University of Tehran
//--	
//-- Last update:		Aug 18, 2024
//--
//-----------------------------------------------------------------------------
//-- 
//-- module name:		hp_riscv__instruction_memory
//-- inputs:			A
//-- outputs:			RD
//--
//-- Desrciption:		Standard RISC-V instruction Memory with variable size
//--			
//-----------------------------------------------------------------------------

//Original version
/*
module hp_riscv__instruction_memory #(
    parameter SIZE = 2048
) (
    A,
    RD
);
  input [31:0] A;
  output [31:0] RD;

  wire [31:0] address;

  reg [7:0] mem[0 : 4*SIZE - 1];
  // // load instructions
  integer i;
  initial begin
    for (i = 0; i < SIZE * 4; i = i + 1) mem[i] = 0;
    $readmemh("memory.dat", mem); //fix the name
    // {mem[11], mem[10], mem[9], mem[8]} ={1'b0, 10'b000100010, 1'b0, 8'd0, 5'd0, 7'b1101111}; // for exception test
  end

  assign address = A;
  assign RD = {mem[address+32'd3], mem[address+32'd2], mem[address+32'd1], mem[address]};

endmodule
*/

//second code good with python
/*
module hp_riscv__instruction_memory #(
    parameter SIZE = 2048          // Number of 32-bit instructions
) (
    input  [31:0] A,               // byte-address
    output [31:0] RD,              // instruction at PC
    output reg [31:0] initial_pc   // PC value read from pc.txt
);

    // Byte-addressable memory
    reg [7:0] mem[0:4*SIZE-1];
    integer i;
    integer file, r;

    initial begin
        // Initialize memory
        for (i = 0; i < 4*SIZE; i = i + 1) 
            mem[i] = 8'b0;

        // Load instructions from memory.dat
        $readmemh("memory.dat", mem, 0, 4*SIZE-1);

        // Load initial PC from pc.txt (single hex value)
        file = $fopen("pc.txt", "r");
        if (file) begin
            r = $fscanf(file, "%h", initial_pc);
            $fclose(file);
        end else begin
            initial_pc = 32'h0; // default if file not found
        end
    end

    // Pack 4 bytes into 32-bit instruction (little-endian)
    assign RD = { mem[A + 3], mem[A + 2], mem[A + 1], mem[A] };

endmodule
*/

module hp_riscv__instruction_memory #(
    parameter SIZE = 65536          //changed, increased the total instruction memory for spike
) (
    input  [31:0] A,                // byte-address from PC
    output [31:0] RD,               // instruction at PC
    output reg [31:0] initial_pc    // PC value read from pc.txt
);

    // Byte-addressable memory (256 KB)
    reg [7:0] mem[0:4*SIZE-1];
    integer i;
    integer file, r;

    initial begin
        // Initialize memory with 0
        for (i = 0; i < 4*SIZE; i = i + 1) 
            mem[i] = 8'b0;

        // Load instructions from memory.dat
        $readmemh("memory.dat", mem);

        // Load initial PC from pc.txt
        file = $fopen("pc.txt", "r");
        if (file) begin
            r = $fscanf(file, "%h", initial_pc);
            $fclose(file);
        end else begin
            initial_pc = 32'h00001000; //changed initial pc
        end
    end

    //for handling pc and get the log of the print module to end
    wire [31:0] mapped_addr = (A >= 32'h80000000) ? (A - 32'h80000000 + 32'h00004000) : A;

    // Pack 4 bytes into 32-bit instruction (little-endian)
    assign RD = { mem[mapped_addr + 3], mem[mapped_addr + 2], mem[mapped_addr + 1], mem[mapped_addr] };

endmodule



  // initial begin
  //     {mem[3], mem[2], mem[1], mem[0]} = {20'h10000, 5'd3, 7'b0110111}; // Lui imm=4096 rd=3 ---> R3 = 4096
  //     {mem[7],mem[6],mem[5],mem[4]} = {12'h001, 5'd3, 3'b000, 5'd3, 7'b0010011}; // addi rd=3 rs1=0 imm=0x1 ---> R3 = 0x10000001
  //     {mem[11],mem[10],mem[9],mem[8]} = {7'd0, 5'd1, 5'd3, 3'b001, 5'd2, 7'b0110011}; // Sll rd=2, rs1=3, rs2=1 ---> R2 = 4096

  //     {mem[15],mem[14],mem[13],mem[12]} = {-12'd1024, 5'd0, 3'b000, 5'd5, 7'b0010011}; //Addi rd=5 rs1=0 imm=-1024 --> R5 = -1024
  //     {mem[19],mem[18],mem[17],mem[16]} = {7'b0100000, 5'd2, 5'd5, 3'b101, 5'd5, 7'b0010011}; //srai rd=5 rs1=5 imm=2 -> R5 = -256
  //     {mem[23],mem[22],mem[21],mem[20]} = {7'b0100000, 5'd5, 5'd2, 3'b000, 5'd6, 7'b0110011}; //sub rd=6 rs1=2 rs2=5 --->R6 = 4352
  //     {mem[27],mem[26],mem[25],mem[24]} = {20'd2, 5'd7, 7'b0010111}; //Auipc rd=7 imm=8192 pc=24 ---> R7 = 8216

  //     {mem[31],mem[30],mem[29],mem[28]} = {7'b0100000, 5'd4, 5'd0, 3'b010, 5'b00000, 7'b0100011}; //SW rs2=R4 rs1=R0 imm=1024 --> mem[1027:1024] = 3072
  //     {mem[35],mem[34],mem[33],mem[32]} = {7'b0100000, 5'd4, 5'd0, 3'b001, 5'b00100, 7'b0100011}; //Sh rs2=R4 rs1=R0 imm=1028 --> mem[1028:1029] = {8'd12,0}
  //     {mem[39],mem[38],mem[37],mem[36]} = {7'b0100000, 5'd7, 5'd0, 3'b000, 5'b01000, 7'b0100011}; //Sb rs2=R7 rs1=R0 imm=1032 --> mem[1032] = 24

  //     {mem[43],mem[42],mem[41],mem[40]} = {12'd1032, 5'd0, 3'b000, 5'd20, 7'b0000011}; //lb rs1 = R0, Imm = 1032, rd=R20 --> R20 = mem[1032] signed = 24
  //     {mem[47],mem[46],mem[45],mem[44]} = {12'd1004, 5'd20, 3'b001, 5'd21, 7'b0000011}; //lh rs1 = R20, Imm = 1004, rd=R21 --> R21 = mem[1029:1028] signed = 3072
  //     {mem[51],mem[50],mem[49],mem[48]} = {12'd1024, 5'd0, 3'b010, 5'd22, 7'b0000011}; //lw rs1 = R0, Imm = 1024, rd=R22 --> R22 = mem[1027:1024] signed = 3072

  //     {mem[55],mem[54],mem[53],mem[52]} = {20'b00000000000000001111, 5'd23, 7'b0110111}; // Lui imm=61440 rd=23 ---> R23 = 61440 = 32'h0000F000
  //     {mem[59],mem[58],mem[57],mem[56]} = {12'd240, 5'd23, 3'b000, 5'd23, 7'b0010011}; //Addi rd=R23 rs1=R23 imm=240 --> R23 = 61680 = 32'h0000F0F0
  //     {mem[63],mem[62],mem[61],mem[60]} = {7'b0100000, 5'd23, 5'd0, 3'b010, 5'b01100, 7'b0100011}; //SW rs2=R23 rs1=R0 imm=1036 --> mem[1039:1036] = 32'h0000F0F0

  //     {mem[67],mem[66],mem[65],mem[64]} = {12'b010000001100, 5'd0, 3'b001, 5'd25, 7'b0000011}; //lh rs1 = R0, Imm = 1036, rd=R25 --> R25 = mem[1037:1036] = -3856 (sign extended)
  //     {mem[71],mem[70],mem[69],mem[68]} = {12'b010000001100, 5'd0, 3'b000, 5'd26, 7'b0000011}; //lb rs1 = R0, Imm = 1036, rd=R26 --> R26 = mem[1036] = -16 (sign extended)

  //     {mem[75],mem[74],mem[73],mem[72]} = {12'b010000001100, 5'd0, 3'b101, 5'd27, 7'b0000011}; //lhu rs1 = R0, Imm = 1036, rd=R27 --> R27 = mem[1037:1036] = 61680 (unsigned)
  //     {mem[79],mem[78],mem[77],mem[76]} = {12'b010000001100, 5'd0, 3'b100, 5'd28, 7'b0000011}; //lbu rs1 = R0, Imm = 1036, rd=R28 --> R28 = mem[1036] = 240 (unsigned)

  //     {mem[83],mem[82],mem[81],mem[80]} = {-12'd37, 5'd0, 3'b000, 5'd29, 7'b0010011}; //Addi rd=R29 rs1=R0 imm=-37 --> R29 = -37
  //     {mem[87],mem[86],mem[85],mem[84]} = {-12'd37, 5'd0, 3'b000, 5'd30, 7'b0010011}; //Addi rd=R30 rs1=R0 imm=-37 --> R30 = -37
  //     // {mem[91],mem[90],mem[89],mem[88]} = {7'd0, 5'd30, 5'd29, 3'b000, 5'd28, 7'b1100011}; //beq rs1=R29 rs2=R30 imm=28 --> pc = 116
  //     {mem[91],mem[90],mem[89],mem[88]} = {7'd0, 5'd30, 5'd29, 3'b001, 5'd12, 7'b1100011}; //bne rs1=R29 rs2=R30 imm=12 --> pc = 92

  //     {mem[95],mem[94],mem[93],mem[92]} = {-12'd30, 5'd0, 3'b000, 5'd30, 7'b0010011}; //Addi rd=R30 rs1=R0 imm=-30 --> R30 = -30
  //     // {mem[99],mem[98],mem[97],mem[96]} = {1'b1, 6'b111111, 5'd30, 5'd29, 3'b101, 5'b11001, 7'b1100011}; //bqe rs1=R29 rs2=R30 imm=28 --> pc = 100
  //     {mem[99],mem[98],mem[97],mem[96]} = {1'b1, 6'b111111, 5'd30, 5'd29, 3'b100, 5'b11001, 7'b1100011}; //blt rs1=R29 rs2=R30 imm=-8 --> pc = 88

  //     {mem[103],mem[102],mem[101],mem[100]} = {1'b0, 10'b0000001010, 1'b0, 8'b0, 5'd31, 7'b1101111}; //jal imm=20 rd=R31 --> R31 = 104, pc = 120
  //     // {mem[103],mem[102],mem[101],mem[100]} = {12'd146, 5'd0, 3'b000, 5'd31, 7'b1100111}; //jalr imm=120 rs1=R0 rd=R31 --> R31 = 104, pc = 120

  //     {mem[123],mem[122],mem[121],mem[120]} = {12'd4, 5'd0, 3'b000, 5'd29, 7'b0010011}; //Addi rd=R29 rs1=R0 imm=4(+4) --> R29 = 4(+4)
  //     {mem[127],mem[126],mem[125],mem[124]} = {12'd3840, 5'd0, 3'b000, 5'd30, 7'b0010011}; //Addi rd=R30 rs1=R0 imm=4294967040(-256) --> R30 = 4294967040(-256)
  //     // {mem[131],mem[130],mem[129],mem[128]} = {7'b0, 5'd29, 5'd30, 3'b010, 5'd28, 7'b0110011}; //Slt rd=R28 rs1=R30 rs2=R29 --> R28 = 1
  //     {mem[131],mem[130],mem[129],mem[128]} = {7'b0, 5'd29, 5'd30, 3'b011, 5'd28, 7'b0110011}; //Sltu rd=R28 rs1=R30 rs2=R29 --> R28 = 0

  //     // {mem[135],mem[134],mem[133],mem[132]} = {7'b0, 5'd29, 5'd30, 3'b110, 5'd12, 7'b1100011}; //Bltu rs1=30 rs2=29 imm=12 --> pc = 136
  //     {mem[135],mem[134],mem[133],mem[132]} = {7'b0, 5'd29, 5'd30, 3'b100, 5'd12, 7'b1100011}; //Blt rs1=30 rs2=29 imm=12 --> pc = 144

  //     {mem[147],mem[146],mem[145],mem[144]} = {7'b0, 5'd29, 5'd30, 3'b111, 5'd12, 7'b1100011}; //Bgeu rs1=30 rs2=29 imm=12 --> pc = 156
  //     // {mem[147],mem[146],mem[145],mem[144]} = {7'b0, 5'd29, 5'd30, 3'b101, 5'd12, 7'b1100011}; //Bge rs1=30 rs2=29 imm=12 --> pc = 148
  // end


