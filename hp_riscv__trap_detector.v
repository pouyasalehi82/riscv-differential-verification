
//without exception but perfect
/*
module hp_riscv__trap_detector(xRet, ret_mode, mem_acc_fault, misaligned_mem, illegal_instr, 
                               instr_acc_fault, misaligned_intr, mem_read, mem_write,
                               start, cause, trap_mode, clr_changes);

       input xRet, mem_acc_fault, misaligned_mem, illegal_instr, instr_acc_fault, 
             misaligned_intr, mem_read, mem_write;

       input [1:0] ret_mode;
       output start, clr_changes;
       output reg [2:0] cause, trap_mode;

       localparam[1:0] mRet = 2'b00, uRet = 2'b01, sRet = 2'b10;
       localparam[2:0] exception_mode = 3'd0, intrrupt_mode = 3'd1, mRet_mode = 3'd2, uRet_mode = 3'd3, sRet_mode = 3'd4;
       localparam[2:0] instr_addr_misaligned = 3'd0, instr_access_fault = 3'd1, illegal_instr_excp = 3'd2, load_addr_misaligned = 3'd3,
                    load_access_fault = 3'd4, store_addr_misaligned = 3'd5, store_access_fault = 3'd6, nop_cause = 3'd7;

       wire mem_fault;
       
       always @(xRet, ret_mode, mem_acc_fault, misaligned_mem, illegal_instr, instr_acc_fault, misaligned_intr, mem_read) begin
              cause = nop_cause;
              trap_mode = exception_mode;

              if(instr_acc_fault)
                     cause = instr_access_fault;

              else if(misaligned_intr)
                     cause = instr_addr_misaligned;

              // else if(illegal_instr)
              //        cause = illegal_instr_excp; //commented the original was not commented

              else if (xRet)
                     trap_mode = (ret_mode == mRet) ? mRet_mode :
                                 (ret_mode == sRet) ? sRet_mode :
                                  uRet_mode;

              else if (misaligned_mem)
                     cause = mem_read ? load_addr_misaligned : store_addr_misaligned;

              else if (mem_acc_fault)
                     cause = mem_read ? load_access_fault : store_access_fault;

              else;

       end
       
       assign mem_fault = (mem_read | mem_write) & (mem_acc_fault | misaligned_mem);
       
       //assign start = xRet | mem_fault | illegal_instr | instr_acc_fault | misaligned_intr; //commented
       //assign start = xRet | mem_fault | instr_acc_fault | misaligned_intr; //added
       //assign clr_changes = start; //commented
assign start = 1'b0; //added
assign clr_changes = 1'b0; //added

endmodule
*/
module hp_riscv__trap_detector(xRet, ret_mode, mem_acc_fault, misaligned_mem, illegal_instr, 
                               instr_acc_fault, misaligned_intr, mem_read, mem_write,
                               start, cause, trap_mode, clr_changes);

       input xRet, mem_acc_fault, misaligned_mem, illegal_instr, instr_acc_fault, 
             misaligned_intr, mem_read, mem_write;

       input [1:0] ret_mode;
       output start, clr_changes;
      output reg [3:0] cause; // changed to 4 bit
       output reg [2:0] trap_mode;

       localparam[1:0] mRet = 2'b00, uRet = 2'b01, sRet = 2'b10, ecall_ret_code = 2'b11;
       localparam[2:0] exception_mode = 3'd0, intrrupt_mode = 3'd1, mRet_mode = 3'd2, uRet_mode = 3'd3, sRet_mode = 3'd4;
       localparam[3:0] instr_addr_misaligned = 4'd0, instr_access_fault = 4'd1, illegal_instr_excp = 4'd2, load_addr_misaligned = 4'd4,  //changed
                       load_access_fault = 4'd5, store_addr_misaligned = 4'd6, store_access_fault = 4'd7, ecall_excp = 4'd11;

       wire mem_fault;
       
       always @(*) begin
              cause = ecall_excp;
              trap_mode = exception_mode;

              if (instr_acc_fault)
                     cause = instr_access_fault;

              else if (misaligned_intr)
                     cause = instr_addr_misaligned;

              else if (illegal_instr)
                     cause = illegal_instr_excp;

              else if (xRet) begin
                     if (ret_mode == ecall_ret_code) begin
                            // changed for ecall
                            trap_mode = exception_mode;
                            cause     = ecall_excp;
                     end else begin
                            trap_mode = (ret_mode == mRet) ? mRet_mode :
                                        (ret_mode == sRet) ? sRet_mode :
                                         uRet_mode;
                     end
              end

              else if (misaligned_mem)
                     cause = mem_read ? load_addr_misaligned : store_addr_misaligned;

              else if (mem_acc_fault)
                     cause = mem_read ? load_access_fault : store_access_fault;
       end
       
       assign mem_fault = (mem_read | mem_write) & (mem_acc_fault | misaligned_mem);
       
       // changed to get log of processor
       assign start = xRet | mem_fault | illegal_instr | instr_acc_fault | misaligned_intr;
       assign clr_changes = start;

endmodule