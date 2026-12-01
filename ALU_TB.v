module ALU_TB();
    reg [31:0] SrcA, SrcB;
    reg [3:0] ALU_Opc;
    wire Zero, Neg, Co, Ov;
    wire [31:0] ALUResult;
    localparam[3:0] Add = 4'd0, Sub = 4'd1, Sll = 4'd2, Srl = 4'd3, Sra = 4'd4, Slt = 4'd5,
                    Sltu = 4'd6, Xor = 4'd7, And = 4'd8, Or = 4'd9, Src2 = 4'd10, Subu = 4'd11;
    hp_riscv__ALU DUT(SrcA, SrcB, ALU_Opc, Neg, Zero, ALUResult);
    integer i;
    initial begin
        for(i = 0; i < 12; i=i+1) begin
            {SrcA, SrcB} = {$random(), $random()};
            ALU_Opc = i;
            #20;
        end
        $stop();
    end
endmodule