`timescale 1ns/1ps
module check;
    reg clk=0, rst=1, start=0;
    reg [127:0] a=0,b=0;
    reg [511:0] expected;
    wire [511:0] c;
    wire busy, done;
    integer fd, n, t, lane, rc;
    reg [255:0] label_text;
    always #5 clk=~clk;
`ifdef SERIAL
    localparam LAT=64;
    serial_mac dut(clk,rst,start,a,b,busy,done,c);
`else
    localparam LAT=10;
    tinytensor dut(clk,rst,start,a,b,busy,done,c);
`endif
    task tick;
        begin @(posedge clk); #1; end
    endtask
    task check_reset;
        begin
            rst=1; start=1; tick();
            if ({busy,done,c} !== 514'b0) $fatal(1,"reset failed");
            rst=0; start=0;
        end
    endtask
    initial begin
        if ($test$plusargs("trace")) begin
`ifdef SERIAL
            $dumpfile("results/serial.vcd");
`else
            $dumpfile("results/array.vcd");
`endif
            $dumpvars(0,check);
        end
        check_reset();
        a='1; b='1; start=1; tick(); start=0;
        repeat(5) tick();
        if ({busy,done} !== 2'b10) $fatal(1,"abort setup failed");
        check_reset();
        $display("PASS reset priority and mid-operation abort");
        fd=$fopen("results/vectors.txt","r");
        if (!fd) $fatal(1,"missing vectors");
        for (n=0; n<263; n=n+1) begin
            rc=$fscanf(fd,"%h %h %h %s",a,b,expected,label_text);
            if (rc!=4) $fatal(1,"bad vector %0d",n);
            start=1; tick();
            if ({busy,done,c} !== {2'b10,512'b0}) $fatal(1,"launch %0d",n);
            a=~a; b=0; // Inputs no longer belong to this transaction.
            for (t=1;t<=LAT;t=t+1) begin
                start=(t==3 || t==LAT);
                tick();
                if (busy !== (t<LAT) || done !== (t==LAT))
                    $fatal(1,"protocol case=%0d edge=%0d",n,t);
            end
            start=0;
            for (lane=0;lane<16;lane=lane+1)
                if (c[32*lane+:32] !== expected[32*lane+:32])
                    $fatal(1,"case=%0s lane=%0d got=%0d expected=%0d",label_text,lane,
                           $signed(c[32*lane+:32]),$signed(expected[32*lane+:32]));
            $display("PASS %0s cycles=%0d C00=%0d",label_text,t-1,$signed(c[31:0]));
            if (n==7 && $test$plusargs("trace")) $dumpoff;
        end
        repeat(3) begin
            tick();
            if ({busy,done,c} !== {2'b00,expected}) $fatal(1,"idle hold");
        end
        $display("PASS 263 matrices (7 directed + 256 random), 4208 lanes, latency=%0d",LAT);
        $finish;
    end
endmodule
