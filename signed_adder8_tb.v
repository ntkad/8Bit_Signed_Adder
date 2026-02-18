`timescale 1ns/1ps

module signed_adder8_tb;

   //Inputs
   reg        clk;
   reg        rst_n;
   reg [7:0]  input_a;
   reg [7:0]  input_b;

   //Outputs
   wire [7:0] adder_out;
   wire       overflow;
   wire       underflow;

   //counting errors
   reg [7:0]  error_count;

   //istantiate DUT
   signed_adder8 uut (
      .clk(clk),
      .rst_n(rst_n),
      .input_a(input_a),
      .input_b(input_b),
      .adder_out(adder_out),
      .overflow(overflow),
      .underflow(underflow)
   );

   //clock 100MHz(10ns period)
   initial clk = 0;
   always #5 clk = ~clk;

   
   function [7:0] compare_outputs (                                                          // ------------------------------------------------------------
                                   input [7:0]    expected_value,                           
                                   input [7:0]    actual_value,
                                   input [8*19:0] signal_name,
                                   input [7:0]    error_count);
      if (expected_value == actual_value ) begin
         $display("  PASS  : %s: Expected = %h, Actual = %h, Time = %t",                            // Comparison function
                  signal_name, expected_value, actual_value, $time);
         compare_outputs = error_count;
      end else begin
         $display("**FAIL**: %s: Expected = %h, Actual = %h, Time = %t",
                  signal_name, expected_value, actual_value, $time);                  
         compare_outputs = error_count + 1;
      end
   endfunction // compare_outputs                                                           // ------------------------------------------------------------


   //Test task
   task run_case;
      input signed [7:0] a;
      input signed [7:0] b;
      reg   signed [8:0] full_sum;
      reg   [7:0]        exp_sum;
      reg                exp_ovf;
      reg                exp_unf;
      begin
         full_sum = a + b;
         exp_sum  = full_sum[7:0];

         exp_ovf = (~a[7]) & (~b[7]) & (exp_sum[7]);
         exp_unf = ( a[7]) & ( b[7]) & (~exp_sum[7]);

         @(negedge clk);
         input_a = a;
         input_b = b;

         //2cycle latency (input reg + output reg)
         @(posedge clk);
         @(posedge clk);
         #1;

         error_count = compare_outputs(exp_sum, adder_out, "adder_out", error_count);
         error_count = compare_outputs({7'b0, exp_ovf}, {7'b0, overflow},  "overflow",  error_count);
         error_count = compare_outputs({7'b0, exp_unf}, {7'b0, underflow}, "underflow", error_count);

         $display("--------------------------------------------------");
      end
   endtask


   initial begin
      $dumpfile("signed_adder8.vcd");
      $dumpvars(0,signed_adder8_tb);

      error_count = 0;
      rst_n =0;
      input_a = 0;
      input_b =0;

      #20 rst_n = 1;

      //normal cases
      run_case(8'sd10,8'sd20);
      run_case(-8'sd10,8'sd20);
      run_case(-8'sd50,-8'sd20);

      // overflow/uderflow cases
      run_case(8'sd127,8'sd1);
      run_case(-8'sd128,-8'sd1);
      run_case(8'sd100,8'sd50);
      run_case(-8'sd100,-8'sd50);

      //edge no overflow
      run_case(  8'sd60,   8'sd60);

      // Final result summary
      if (error_count == 0) begin
         $display("\n\n----------SIMULATION PASSED----------");
         $display("----------RTL SIMULATION   ----------\n\n");
      end else begin
         $display("\n\n----------SIMULATION FAILED----------");
         $display("----------RTL SIMULATION   ----------");
         $display("---------- %d ERRORS TOTAL----------\n\n", error_count);
      end

      $finish;
   end // initial begin

endmodule
