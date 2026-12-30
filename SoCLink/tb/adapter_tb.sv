`timescale 1ns/1ps
module adapter_tb;
    reg clk=0, resetn=0;
    always #5 clk=~clk;
    wire [31:0] awaddr, wdata, araddr;
    wire [2:0] awprot, arprot;
    wire [3:0] wstrb;
    wire awvalid, wvalid, arvalid, bready, rready;
    wire awready, wready, arready, bvalid, rvalid;
    wire [1:0] bresp, rresp;
    wire [31:0] rdata, gpio_out, gpio_dir;
    reg [31:0] gpio_in=0;
    wire irq, tx;
    wire rx=tx;
    reg req=0,store;
    reg [31:0] address,value;
    reg [3:0] bytes;
    wire accept,done,fault;
    wire [31:0] result;
    rv_adapter host(.*);
    soclink dut(.*);
    task automatic op(input bit write_op,input [31:0] addr,d,input [3:0] mask,input bit error);
        begin
            while(!accept) @(negedge clk);
            req=1; store=write_op; address=addr; value=d; bytes=mask;
            @(negedge clk); req=0; address='x; value='x;
            while(!done) @(negedge clk);
            assert(fault===error && (write_op || result===d)) else $fatal(1,"adapter %h",addr);
        end
    endtask
    initial begin #10000; $fatal(1,"adapter timeout"); end
    initial begin
        $dumpfile("results/adapter.vcd"); $dumpvars(0,adapter_tb);
        repeat(3) @(negedge clk); resetn=1; @(negedge clk);
        op(1,'h40003000,'h12345678,15,0);
        op(1,'h40003000,'haabbccdd,3,0);
        op(0,'h40003000,'h1234ccdd,0,0);
        op(1,'h40000008,1,15,0);
        op(0,'h40000008,1,0,0);
        op(0,'h40004000,0,0,1);
        op(1,'h40000000,0,15,1);
        $display("PASS adapter to subsystem, 7 requests");
        $finish;
    end
endmodule
