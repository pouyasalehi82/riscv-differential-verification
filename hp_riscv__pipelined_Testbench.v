//-----------------------------------------------------------------------------
//-- 
//-- Project:			HP_RISC-V (High-Performance RISC-V)
//-- 
//-- Implemented by:	Saeed Safari, Sadra Ghavami, Alireza Saghaeian, Mohammad Amin Alinejad
//-- 					High-Performance Embedded Architecture Lab. (HiPEAL), 
//--					ECE School, College of Engineering, 
//--					University of Tehran
//--	
//-- Last update:		March 1, 2024
//--
//-----------------------------------------------------------------------------
//-- 
//-- module name:		hp_riscv__pipelined_testbench
//-- inputs:			-
//-- outputs:	        -
//--
//-- Desrciption:		Simple testbench to verify pipelined RV32I processor
//--			
//-----------------------------------------------------------------------------

/*
`timescale 1ns / 1ns
module hp_riscv__pipelined_testbench ();

  reg clk = 1'b0, rst = 1'b0;

  hp_riscv__RV32IM_pipelined UUT (
      .clk(clk),
      .rst(rst)
  );

  always #1 clk = ~clk;

  integer i;
  initial begin
    #2 rst = 1'b1;
    #3 rst = 1'b0;
    // // #6915 $stop;
    // #910;
    // for( i = 0; i<20000; i = i + 1)
    //     #20 $stop;
    // @(UUT.datapath.old_PC == 32'd144) begin
    // #0 $stop;
    // end
    // #200000 $stop;
  end
  always @(posedge clk) begin
    if (UUT.PC_IF == 32'hfc) $stop;
  end
endmodule
*/

//akharin
/*
`define SIMULATION =1  

`timescale 1ns / 1ns
module hp_riscv__pipelined_testbench ();

  reg clk = 1'b0, rst = 1'b0;

  hp_riscv__RV32IM_pipelined UUT (
      .clk(clk),
      .rst(rst)
  );

  always #1 clk = ~clk;

  integer i;
  initial begin
    #2 rst = 1'b1;
    #3 rst = 1'b0;
  end

  always @(posedge clk) begin
    if (UUT.PC_IF == 32'hFFFFFFFF) $stop;
  end

// always @(posedge clk) begin //for run_allV2.py
//     if (UUT.Inst_WB_sim == 32'h10500073) begin
//       $display("SUCCESS: WFI instruction reached WB stage. End of program!");
//       $stop;
//     end
// end

// always @(posedge clk) begin
//     if (UUT.Inst_WB_sim == 32'h10500073 || UUT.Inst_WB_sim == 32'h00000073) begin
//       $display("SUCCESS: End of Program (WFI or ECALL) reached WB stage!");
//       $stop;
//     end
//   end


  

endmodule

*/

//very good but issues
/*
`define SIMULATION 1

`timescale 1ns / 1ns
module hp_riscv__pipelined_testbench ();

  reg clk = 1'b0, rst = 1'b0;

  hp_riscv__RV32IM_pipelined UUT (
      .clk(clk),
      .rst(rst)
  );

  // تولید کلاک
  always #1 clk = ~clk;

  // اعمال ریست اولیه
  initial begin
    #2 rst = 1'b1;
    #3 rst = 1'b0;
  end

  // -------------------------------------------------------------
  // خواندن PC پایانی از فایل end_pc.txt
  // -------------------------------------------------------------
  reg [31:0] end_pc;
  integer file_end, r_end;

  initial begin
    file_end = $fopen("end_pc.txt", "r");
    if (file_end) begin
      r_end = $fscanf(file_end, "%h", end_pc);
      $fclose(file_end);
    end else begin
      end_pc = 32'hFFFFFFFF;
    end
  end

  // -------------------------------------------------------------
  // شرط توقف: فقط با رسیدن به خود end_pc در انتهای برنامه
  // -------------------------------------------------------------
  integer end_hit_count = 0;

  always @(posedge clk) begin
    // وقتی PC دقیقاً به آدرس انتهای برنامه رسید
    if (end_pc != 32'hFFFFFFFF && UUT.PC_IF == end_pc) begin
      end_hit_count <= end_hit_count + 1;
      // اجازه میدهیم ۲ بار حلقه پایانی تکرار شود تا آخرین دستور هم در WB چاپ شود
      if (end_hit_count >= 2) begin
        $display("\n=======================================================");
        $display(" [SUCCESS] Reached target END PC (%h)!", end_pc);
        $display(" All instructions executed. Simulation finished.");
        $display("=======================================================\n");
        #40;
        $finish;
      end
    end
  end

endmodule
*/

`define SIMULATION 1
`timescale 1ns / 1ns

module hp_riscv__pipelined_testbench ();

  reg clk = 1'b0, rst = 1'b0;

  hp_riscv__RV32IM_pipelined UUT (
      .clk(clk),
      .rst(rst)
  );

  always #1 clk = ~clk;

  initial begin
    #2 rst = 1'b1;
    #3 rst = 1'b0;
  end

  reg [31:0] prev_pc = 32'h0;
  reg [7:0] infinite_loop_counter = 8'd0;

  always @(posedge clk) begin
    if (UUT.PC_IF != prev_pc) begin
        if (UUT.PC_IF == prev_pc - 32'd8 || UUT.PC_IF == prev_pc - 32'd4) begin
            infinite_loop_counter <= infinite_loop_counter + 1;
        end else begin
            infinite_loop_counter <= 0; 
        end
        prev_pc <= UUT.PC_IF;
    end

    if (infinite_loop_counter > 20) begin
        $display("\n=======================================================");
        if (UUT.MemWData_WB_sim == 32'd1)
            $display(" [SUCCESS] RISC-V Test Passed! (tohost = 1)");
        else
            $display(" [FAILED] RISC-V Test Failed! Error Code: %0d", UUT.MemWData_WB_sim);
        $display("=======================================================\n");
        #10;
        $finish;
    end
  end

endmodule