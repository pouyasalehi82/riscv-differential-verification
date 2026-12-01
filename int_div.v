//V1
/*
`define IDLE  3'b000      // Wait for new division
`define CHECK 3'b001      // Check for divide by zero
`define INIT  3'b010      // Division initialization step
`define CALC  3'b011      // Division iterative steps
`define DONE  3'b110      // Final step

module int_div (
    clk, sclr, start, stall, a, b, busy, done, div_by_zero, quotient, rem
);

    parameter WIDTH = 8;  // Operand width in bits

    input clk;                       // Clock
    input sclr;                      // Synchronous clear
    input start;                     // Start division
    input stall;                     // Wait for ~stall to start again
    input signed [WIDTH-1:0] a;     // Dividend
    input signed [WIDTH-1:0] b;     // Divisor

    output reg busy;                 // Division in progress
    output reg done;                 // Division complete
    output reg div_by_zero;          // Divide by zero flag
    output reg signed [WIDTH-1:0] quotient;  // Quotient
    output reg signed [WIDTH-1:0] rem;       // Remainder

    localparam WIDTHU = WIDTH - 1;  // Unsigned operands are 1 bit narrower
    localparam ITER = WIDTHU;       // Iteration count: unsigned input width

    // Controller signals
    reg [2:0] ps, ns;
    reg ld_AU, ld_BU;
    reg clr_CNT, en_CNT;
    reg clr_AQ, ld_AQ;
    reg clr_q, q_on_out;
    reg clr_rem, acc_on_out;

    // Divider Data-Path
    wire a_sign, b_sign, sign_diff;
    assign a_sign = a[WIDTH-1];
    assign b_sign = b[WIDTH-1];
    assign sign_diff = a_sign ^ b_sign;

    wire b_is_zero = ~|b;
    wire a_is_zero = ~|a;

    reg [WIDTHU-1:0] au_reg;
    reg [WIDTHU-1:0] bu_reg;

    always @(posedge clk) begin
        if (sclr)
            au_reg <= 0;
        else if (ld_AU)
            au_reg <= (a_sign) ? -a[WIDTHU-1:0] : a[WIDTHU-1:0];
    end

    always @(posedge clk) begin
        if (sclr)
            bu_reg <= 0;
        else if (ld_BU)
            bu_reg <= (b_sign) ? -b[WIDTHU-1:0] : b[WIDTHU-1:0];
    end

    // Counter for division iterations
    reg [$clog2(ITER):0] cnt_out;
    always @(posedge clk) begin
        if (clr_CNT)
            cnt_out <= 0;
        else if (en_CNT)
            cnt_out <= cnt_out + 1;
    end

    // Division algorithm step
    reg [WIDTHU-1:0] q, q_next;
    reg [WIDTHU:0] acc, acc_next;

    always @(*) begin
        if (acc >= {1'b0, bu_reg}) begin
            acc_next = acc - bu_reg;
            {acc_next, q_next} = {acc_next[WIDTHU-1:0], q, 1'b1};
        end else begin
            {acc_next, q_next} = {acc, q} << 1;
        end
    end

    always @(posedge clk) begin
        if (clr_AQ)
            {acc, q} <= {{WIDTHU{1'b0}}, au_reg, 1'b0};
        else if (ld_AQ)
            {acc, q} <= {acc_next, q_next};
    end

    // Output logic
    always @(*) begin
        quotient = 0;
        rem = 0;
        if (q_on_out)
            quotient = (sign_diff && ~a_is_zero) ? {1'b1, -q} : {1'b0, q};
        if (acc_on_out)
            rem = a_sign ? -(acc >> 1) : (acc >> 1);
    end
    

    // Put 2's comp of quotient on the output if a and b have different signs
    //assign quotient = q_on_out   ? ((sign_diff && ~a_is_zero) ? {1'b1, -q} : {1'b0, q} ) : 0;

    // Put 2's comp of the remainder on the output if a is negative
    //assign rem      = acc_on_out ? (a_sign ? -(acc >> 1) : (acc >> 1) ): 0;

    // Divider controller FSM
    always @(posedge clk) begin
        if (sclr)
            ps <= `IDLE;
        else
            ps <= ns;
    end

    always @(*) begin
        case (ps)
            `IDLE:  ns = start ? `CHECK : `IDLE;
            `CHECK: ns = b_is_zero ? `IDLE : `INIT;
            `INIT:  ns = `CALC;
            `CALC:  ns = (cnt_out == ITER-1) ? `DONE : `CALC;
            `DONE:  ns = stall ? `DONE : `IDLE;
            default: ns = `IDLE;
        endcase
    end

    always @(*) begin
        {ld_AU, ld_BU, clr_CNT, en_CNT, clr_AQ, ld_AQ, clr_q, q_on_out, clr_rem,
         acc_on_out, busy, done, div_by_zero} = 0;

        case (ps)
            `IDLE: ;
            `CHECK: begin
                busy = 1'b1;
                clr_q = 1'b1;
                clr_rem = 1'b1;
                ld_AU = 1'b1;
                ld_BU = 1'b1;
                if (b_is_zero)
                    div_by_zero = 1'b1;
            end
            `INIT: begin
                busy = 1'b1;
                clr_CNT = 1'b1;
                clr_AQ = 1'b1;
            end
            `CALC: begin
                busy = 1'b1;
                en_CNT = 1'b1;
                ld_AQ = 1'b1;
            end
            `DONE: begin
                q_on_out = 1'b1;
                acc_on_out = 1'b1;
                done = 1'b1;
            end
            default: ;
        endcase
    end

endmodule
*/

`define IDLE  3'b000 
`define CHECK 3'b001 
`define INIT  3'b010 
`define CALC  3'b011 
`define DONE  3'b110 

module int_div (
    clk, sclr, start, stall, a, b, busy, done, div_by_zero, quotient, rem
);

    parameter WIDTH = 8;

    input clk;
    input sclr;
    input start;
    input stall;

    input  signed [WIDTH-1:0] a;   // dividend
    input  signed [WIDTH-1:0] b;   // divisor

    output reg busy;
    output reg done;
    output reg div_by_zero;

    output signed [WIDTH-1:0] quotient;
    output signed [WIDTH-1:0] rem;

    localparam WIDTHU = WIDTH - 1;
    localparam ITER   = WIDTHU;

    // FSM state registers
    reg [2:0] ps, ns;

    // Control
    reg ld_AU, ld_BU;
    reg clr_CNT, en_CNT;
    reg clr_AQ, ld_AQ;
    reg clr_q, q_on_out;
    reg clr_rem, acc_on_out;

    //
    // ------------------------------
    //  SIGN & ZERO CHECKS
    // ------------------------------
    //
    wire a_sign = a[WIDTH-1];
    wire b_sign = b[WIDTH-1];
    wire sign_diff = a_sign ^ b_sign;

    wire b_is_zero = ~|b;
    wire a_is_zero = ~|a;

    //
    // ------------------------------
    //  INPUT REGISTERING (ABS VALUES)
    // ------------------------------
    //
    reg signed [WIDTHU-1:0] au_reg;
    reg signed [WIDTHU-1:0] bu_reg;

    always @(posedge clk) begin
        if (sclr)
            au_reg <= 0;
        else if (ld_AU)
            au_reg <= (a_sign ? -a[WIDTHU-1:0] : a[WIDTHU-1:0]);
    end

    always @(posedge clk) begin
        if (sclr)
            bu_reg <= 0;
        else if (ld_BU)
            bu_reg <= (b_sign ? -b[WIDTHU-1:0] : b[WIDTHU-1:0]);
    end

    //
    // ------------------------------
    //  ITERATION COUNTER
    // ------------------------------
    //
    reg [$clog2(ITER):0] cnt_out;

    always @(posedge clk) begin
        if (clr_CNT)
            cnt_out <= 0;
        else if (en_CNT)
            cnt_out <= cnt_out + 1;
    end

    //
    // ------------------------------
    //  DIVIDER DATAPATH (SIGNED)
    // ------------------------------
    //
    reg signed [WIDTHU-1:0] q, q_next;
    reg signed [WIDTHU:0]   acc, acc_next;

    // Combinational next-state logic for acc and q
    always @(*) begin
        if (acc >= {1'b0, bu_reg}) begin
            // subtraction + shift in 1
            acc_next = acc - bu_reg;
            {acc_next, q_next} = {acc_next[WIDTHU-1:0], q, 1'b1};
        end else begin
            // shift only
            {acc_next, q_next} = {acc, q} << 1;
        end
    end

    // Registered update for acc and q
    always @(posedge clk) begin
        if (clr_AQ)
            {acc, q} <= {{WIDTHU{1'b0}}, au_reg, 1'b0};
        else if (ld_AQ)
            {acc, q} <= {acc_next, q_next};
    end

    
    assign quotient =
        q_on_out
            ? ((sign_diff && ~a_is_zero) ? {1'b1, -q} : {1'b0, q})
            : {WIDTH{1'b0}};

    assign rem =
        acc_on_out
            ? (a_sign ? -(acc >>> 1) : (acc >>> 1))
            : {WIDTH{1'b0}};

    
    always @(posedge clk) begin
        if (sclr)
            ps <= `IDLE;
        else
            ps <= ns;
    end

    always @(*) begin
        case (ps)
            `IDLE:  ns = start ? `CHECK : `IDLE;
            `CHECK: ns = b_is_zero ? `IDLE : `INIT;
            `INIT:  ns = `CALC;
            `CALC:  ns = (cnt_out == ITER-1) ? `DONE : `CALC;
            `DONE:  ns = stall ? `DONE : `IDLE;
            default: ns = `IDLE;
        endcase
    end

    //
    // ------------------------------
    //  FSM OUTPUTS
    // ------------------------------
    //
    always @(*) begin
        {ld_AU, ld_BU, clr_CNT, en_CNT, clr_AQ, ld_AQ, clr_q, q_on_out,
         clr_rem, acc_on_out, busy, done, div_by_zero} = 0;

        case (ps)
            `IDLE: ;

            `CHECK: begin
                busy     = 1'b1;
                clr_q    = 1'b1;
                clr_rem  = 1'b1;
                ld_AU    = 1'b1;
                ld_BU    = 1'b1;
                if (b_is_zero)
                    div_by_zero = 1'b1;
            end

            `INIT: begin
                busy     = 1'b1;
                clr_CNT  = 1'b1;
                clr_AQ   = 1'b1;
            end

            `CALC: begin
                busy     = 1'b1;
                en_CNT   = 1'b1;
                ld_AQ    = 1'b1;
            end

            `DONE: begin
                q_on_out    = 1'b1;
                acc_on_out  = 1'b1;
                done        = 1'b1;
            end
        endcase
    end

endmodule
