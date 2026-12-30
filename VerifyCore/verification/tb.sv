`timescale 1ns/1ps
`include "verification/bus.sv"
module ram_model(input logic clk,valid,ready,wr,input logic [31:0] addr,payload,
                 output wire [31:0] mem_data);
 logic [31:0] ram[0:1023];
 initial for(integer i=0;i<1024;i++) ram[i]=32'hdeadbeef ^ (i*32'h10203);
 assign mem_data=ram[addr[11:2]];
 always @(posedge clk) if(valid && ready && wr) ram[addr[11:2]]<=payload;
endmodule

module tb;
 bit clk;
 always #5 clk=~clk;
 bus_if b(clk);
 `CONNECT_DMA(b);
 ram_model mem(clk,b.valid,b.ready,b.wr,b.addr,b.payload,b.mem_data);
 typedef struct packed {
   logic [31:0] id;
   logic rst,we;
   logic [2:0] regno;
   logic [31:0] x;
   logic ready;
   logic [1:0] phase;
   logic [31:0] a,data;
   logic [2:0] status;
   logic intr;
   logic [6:0] left;
   logic [31:0] csr;
 } transaction;
 transaction t;
 integer fd,rc,cycles=0,last=0,delay=0;
 logic [31:0] gold[0:1023];
 logic stalled=0;
 logic [64:0] held;
 task automatic drive(input transaction q);
   b.rst=q.rst; b.we=q.we; b.regno=q.regno; b.wdata=q.x; b.ready=q.ready;
 endtask
 task automatic scoreboard(input transaction q);
   if(b.rst) begin
     assert({b.valid,b.wr,b.irq,b.start}===0) else $fatal(1,"RESET_ACTIVITY");
   end else begin
     assert(dut.state===q.phase) else $fatal(1,"FSM expected=%d actual=%d",q.phase,dut.state);
     assert({b.error,b.done,b.busy}===q.status) else $fatal(1,"STATUS");
     assert(b.irq===q.intr) else $fatal(1,"IRQ");
     assert(dut.left===q.left) else $fatal(1,"COUNT");
     assert(b.rdata===q.csr) else $fatal(1,"CSR");
     assert(b.start===(b.we && b.regno==4 && b.wdata[0] && !b.busy)) else $fatal(1,"START");
     assert(b.valid===(q.phase!=0) && b.wr===(q.phase==2)) else $fatal(1,"UNAUTHORIZED");
     if(stalled) assert({b.wr,b.addr,b.payload}===held) else $fatal(1,"STABILITY");
     if(b.valid) begin
       assert(b.addr===q.a) else $fatal(1,"ADDRESS expected=%h actual=%h",q.a,b.addr);
       assert((b.wr?b.payload:b.mem_data)===q.data) else $fatal(1,"DATA");
     end
   end
 endtask
 task automatic monitor;
   if(t.id!=last) begin
     if(last) $display("PASS %0d",last);
     last=t.id; $display("BEGIN %0d",last);
   end
   scoreboard(t);
   if(b.rst) begin
     $display("BIN reset_%0d",cycles==0?0:dut.state);
     delay=0;
   end else begin
     if(!b.busy) $display("BIN state_0");
     if(b.irq) $display("BIN interrupt");
     if(b.valid && !b.ready) delay++;
     if(b.valid && b.ready) begin
       $display("BIN state_%0d",dut.state);
       $display("BIN stall_%0d_%0d",b.wr,delay==0?0:delay==1?1:delay<8?2:3);
       delay=0;
     end
   end
   stalled=b.valid && !b.ready;
   held={b.wr,b.addr,b.payload};
   cycles++;
 endtask
 initial begin
   if($test$plusargs("wave")) begin
     $dumpfile("results/dma.vcd"); $dumpvars(0,tb.dut);
   end
   fd=$fopen("build/vectors","r");
   if(!fd) $fatal(1,"missing input");
   forever begin
     rc=$fscanf(fd,"%h %h %h %h %h %h %h %h %h %h %h %h %h\n",
       t.id,t.rst,t.we,t.regno,t.x,t.ready,t.phase,t.a,t.data,t.status,t.intr,t.left,t.csr);
     if(rc!=13) begin
       if(!$feof(fd)) $fatal(1,"bad vector");
       $readmemh("build/gold",gold);
       for(integer k=0;k<1024;k++)
         assert(mem.ram[k]===gold[k]) else $fatal(1,"FINAL_RAM %d",k);
       $display("PASS %0d",last);
       $display("COMPLETE %0d",cycles);
       $finish;
     end
     drive(t);
     #2; monitor();
     @(negedge clk);
   end
 end
endmodule
