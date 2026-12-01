//By sadre
/*
//-----------------------------------------------------------------------------
//-- 
//-- Project:			HP_RISC-V (High-Performance RISC-V)
//-- 
//-- Implemented by:	Saeed Safari, Sadra Ghavami, Alireza Saghaeian, Mohammad Amin Alinejad
//-- 					High-Performance Embedded Architecture Lab. (HiPEAL), 
//--					ECE School, College of Engineering, 
//--					University of Tehran
//--	
//-- Last update:		May 2, 2024
//--
//-----------------------------------------------------------------------------
//-- 
//-- module name:		hp_riscv__ALU
//-- inputs:			srcA, srcB, ALU_control
//-- outputs:	        neg, zero, ov, c, operation_result
//--
//-- Desrciption:		Standard RISC-V ALU
//--			
//-----------------------------------------------------------------------------

module hp_riscv__ALU(srcA, srcB, ALU_control, neg, zero, c, ov, operation_result);
    input signed[31:0] srcA, srcB;
    input[3:0] ALU_control;

    output zero, c, ov, neg;
    reg co;
    output reg signed[31:0] operation_result;

    localparam[3:0] ALU_control_add = 4'd0, ALU_control_sub = 4'd1, ALU_control_sll = 4'd2, ALU_control_srl = 4'd3, ALU_control_sra = 4'd4,
                    ALU_control_xor = 4'd5, ALU_control_and = 4'd6, ALU_control_or = 4'd7, ALU_control_src2 = 4'd8, ALU_control_src1 = 4'd9;

    always @(*) begin
        case(ALU_control)

            ALU_control_add:  {co, operation_result} = srcA + srcB;

            // ALU_control_sub:  {co, operation_result} = srcA - srcB;

            ALU_control_sub:  {co, operation_result} = srcA + ~srcB + 1'b1;

            // ALU_control_sll:  {co, operation_result} = srcA << srcB;

            ALU_control_sll:  operation_result = srcA << srcB;

            // ALU_control_srl:  {co, operation_result} = srcA >> srcB;

            ALU_control_srl:  operation_result = srcA >> srcB;

            // ALU_control_sra:  {co, operation_result} = srcA >>> srcB;

            ALU_control_sra:  operation_result = srcA >>> srcB;

            ALU_control_xor:  operation_result = srcA ^ srcB;

            ALU_control_and:  operation_result = srcA & srcB;

            ALU_control_or:   operation_result = srcA | srcB;

            ALU_control_src2: operation_result = srcB;

            ALU_control_src1: operation_result = srcA;
            
        endcase
    end

    assign zero = ~(|{operation_result});

    assign neg = operation_result[31];

    // assign c = (ALU_control == ALU_control_sub) ? ~co : co;
    assign c = co;


    assign ov = (ALU_control == ALU_control_add) ? ~(srcA[31] ^ srcB[31]) & (operation_result[31] ^ srcA[31]) :
                (ALU_control == ALU_control_sub) ?  (srcA[31] ^ srcB[31]) & (operation_result[31] ^ srcA[31]) : 0;

endmodule

*/


module hp_riscv__ALU(srcA, srcB, ALU_control, neg, zero, c, ov, operation_result);
    input signed[31:0] srcA, srcB;
    input[3:0] ALU_control;

    output zero, c, ov, neg;
    reg co;
    output reg signed[31:0] operation_result;

    localparam[3:0] ALU_control_add = 4'd0, ALU_control_sub = 4'd1, ALU_control_sll = 4'd2, ALU_control_srl = 4'd3, ALU_control_sra = 4'd4,
                    ALU_control_xor = 4'd5, ALU_control_and = 4'd6, ALU_control_or = 4'd7, ALU_control_src2 = 4'd8, ALU_control_src1 = 4'd9;

    always @(*) begin
        case(ALU_control)

            ALU_control_add:  {co, operation_result} = srcA + srcB;

            // ALU_control_sub:  {co, operation_result} = srcA - srcB;

            ALU_control_sub:  {co, operation_result} = srcA + ~srcB + 1'b1;

            // ALU_control_sll:  {co, operation_result} = srcA << srcB;

            //ALU_control_sll:  operation_result = srcA << srcB; Bad
            ALU_control_sll:  operation_result = srcA << srcB[4:0];

            // ALU_control_srl:  {co, operation_result} = srcA >> srcB;

            //ALU_control_srl:  operation_result = srcA >> srcB; Bad
            ALU_control_srl:  operation_result = $unsigned(srcA) >> srcB[4:0];

            // ALU_control_sra:  {co, operation_result} = srcA >>> srcB;

            //ALU_control_sra:  operation_result = srcA >>> srcB; Bad
            ALU_control_sra:  operation_result = srcA >>> srcB[4:0];

            ALU_control_xor:  operation_result = srcA ^ srcB;

            ALU_control_and:  operation_result = srcA & srcB;

            ALU_control_or:   operation_result = srcA | srcB;

            ALU_control_src2: operation_result = srcB;

            ALU_control_src1: operation_result = srcA;
            
        endcase
    end

    assign zero = ~(|{operation_result});

    assign neg = operation_result[31];

    // assign c = (ALU_control == ALU_control_sub) ? ~co : co;
    assign c = co;


    assign ov = (ALU_control == ALU_control_add) ? ~(srcA[31] ^ srcB[31]) & (operation_result[31] ^ srcA[31]) :
                (ALU_control == ALU_control_sub) ?  (srcA[31] ^ srcB[31]) & (operation_result[31] ^ srcA[31]) : 0;

endmodule