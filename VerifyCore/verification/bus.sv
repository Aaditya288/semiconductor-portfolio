interface bus_if(input logic clk);
 logic rst,we,ready;
 logic [2:0] regno;
 logic [31:0] wdata,mem_data;
 wire [31:0] addr,payload,rdata;
 wire valid,wr,busy,done,error,irq,start;
endinterface

`define CONNECT_DMA(b) dma dut(.clk(b.clk),.rst(b.rst),.we(b.we),.ready(b.ready), \
 .regno(b.regno),.wdata(b.wdata),.mem_data(b.mem_data),.addr(b.addr), \
 .payload(b.payload),.rdata(b.rdata),.valid(b.valid),.wr(b.wr), \
 .busy(b.busy),.done(b.done),.error(b.error),.irq(b.irq),.start(b.start))
