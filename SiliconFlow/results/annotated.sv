`timescale 1ns/1ps
module check;
 reg clk=0,rst,in_valid;
 reg [3:0] op;
 reg [31:0] a,b;
 wire [31:0] result;
 wire out_valid,zero,carry,overflow;
 alu dut(.*);
 initial $sdf_annotate("layouts/base_20_45/final.sdf",dut);
 reg [35:0] expected;
 reg [109:0] vec;
 integer fd,i;
 string file_name,trace;
 initial begin
   if (!$value$plusargs("DATA=%s",file_name)) $fatal(1,"DATA missing");
   fd=$fopen(file_name,"r");
   if (!fd) $fatal(1,"open");
   if ($value$plusargs("TRACE=%s",trace)) begin
     $dumpfile(trace); $dumpvars(1,check);
   end
   for(i=0;i<14100;i=i+1) begin
     if($fscanf(fd,"%h",vec)!=1) $fatal(1,"short input");
     {rst,in_valid,op,a,b,expected}=vec;
     #10 clk=1;
     #7;
     if({out_valid,zero,carry,overflow,result} !== expected)
       $fatal(1,"edge %0d expected %h got %h",i,expected,{out_valid,zero,carry,overflow,result});
     #3 clk=0;
   end
   $display("PASS %0d cycles",i);
   $finish;
 end
endmodule
