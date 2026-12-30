`timescale 1ns/1ps
module system_tb #(parameter integer WAITS=2);
    reg clk=0, resetn=0;
    always #5 clk=~clk;
    reg [31:0] awaddr, wdata, araddr;
    reg [2:0] awprot, arprot;
    reg [3:0] wstrb;
    reg awvalid, wvalid, arvalid, bready, rready;
    wire awready, wready, arready, bvalid, rvalid;
    wire [1:0] bresp, rresp;
    wire [31:0] rdata, gpio_out, gpio_dir;
    reg [31:0] gpio_in=0;
    wire irq, tx;
    reg loopback=1, pin=1;
    wire rx = loopback ? tx : pin;
    soclink #(.WAITS(WAITS)) dut(.*);
    localparam G=32'h40000000, T=G+4096, U=T+4096, B=U+4096;
    integer nw=0,nr=0,stalls=0,commits=0;
    reg [31:0] model[0:15];
    integer k;
    task automatic reset_bus;
        begin
            resetn=0; awvalid=0; wvalid=0; arvalid=0; bready=0; rready=0;
            awaddr=0; araddr=0; awprot=0; arprot=0; wdata=0; wstrb=0;
            for(k=0;k<16;k=k+1) model[k]=0;
            repeat(3) @(negedge clk);
            assert ({bvalid,rvalid,dut.psel,irq,gpio_out,gpio_dir,tx}===1)
                else $fatal(1,"reset outputs");
            resetn=1;
            @(negedge clk);
        end
    endtask
    // Drive on falling edges and sample handshakes on rising edges.
    task automatic send_aw(input [31:0] a,input integer delay_n);
        begin
            repeat(delay_n) @(negedge clk);
            awaddr=a; awprot=a[4:2]; awvalid=1;
            do @(posedge clk); while(!awready);
            @(negedge clk); awvalid=0; awaddr='x; awprot='x;
        end
    endtask
    task automatic send_w(input [31:0] d,input [3:0] s,input integer delay_n);
        begin
            repeat(delay_n) @(negedge clk);
            wdata=d; wstrb=s; wvalid=1;
            do @(posedge clk); while(!wready);
            @(negedge clk); wvalid=0; wdata='x; wstrb='x;
        end
    endtask
    task automatic send_ar(input [31:0] a);
        begin
            araddr=a; arprot=~a[4:2]; arvalid=1;
            do @(posedge clk); while(!arready);
            @(negedge clk); arvalid=0; araddr='x; arprot='x;
        end
    endtask
    task automatic get_b(input [1:0] code,input integer hold_n);
        begin
            while(bvalid!==1) @(negedge clk);
            repeat(hold_n) @(negedge clk);
            assert (bresp===code) else $fatal(1,"BRESP %b expected %b",bresp,code);
            bready=1; @(negedge clk); bready=0; nw=nw+1;
        end
    endtask
    task automatic wr(input [31:0] a,d,input [3:0] s,input [1:0] code,
                      input integer skew,hold_n);
        begin
            fork
                send_aw(a,skew<0 ? -skew : 0);
                send_w(d,s,skew>0 ? skew : 0);
            join
            get_b(code,hold_n);
        end
    endtask
    task automatic rd(input [31:0] a,d,input [1:0] code,input integer hold_n);
        begin
            send_ar(a);
            while(rvalid!==1) @(negedge clk);
            repeat(hold_n) @(negedge clk);
            assert ({rresp,rdata}==={code,d})
                else $fatal(1,"read %h got %b %h expected %b %h",a,rresp,rdata,code,d);
            rready=1; @(negedge clk); rready=0; nr=nr+1;
        end
    endtask
    // Independent reference update by byte, checked via subsequent AXI reads.
    task automatic bank_write(input integer idx,input [31:0] d,input [3:0] s,
                              input integer skew,hold_n);
        integer j;
        begin
            wr(B+idx*4,d,s,0,skew,hold_n);
            for(j=0;j<4;j=j+1) if(s[j]) model[idx][8*j+:8]=d[8*j+:8];
        end
    endtask

    wire [74:0] payload = {dut.pprot,dut.paddr,dut.pwrite,dut.pwdata,dut.pstrb,dut.psel[2:0]};
    reg [74:0] last;
    reg [3:0] oldsel;
    reg w_complete, r_complete;
    function automatic bit mapped(input [31:0] a);
        mapped = a>=32'h40000000 && a<32'h40004000 && a%4==0;
    endfunction
    reg pending, bs, rs, have_a, have_w, have_r;
    reg [1:0] oldb;
    reg [33:0] oldr;
    integer waits;
    reg [31:0] ca,cd,cr;
    reg [3:0] cs;
    reg [2:0] cp,cq;
    always @(posedge clk) begin
        if (!resetn) begin
            w_complete=0; r_complete=0;
            pending=0; bs=0; rs=0; have_a=0; have_w=0; have_r=0; waits=0;
        end else begin
            assert (dut.penable===pending) else $fatal(1,"APB phase");
            if (pending) assert ({payload,dut.psel}==={last,oldsel}) else $fatal(1,"unstable APB");
            if (|dut.psel) begin
                assert (dut.psel===(4'b1<<dut.paddr[13:12]) && dut.paddr[31:14]==18'h10000)
                    else $fatal(1,"decode");
                if(dut.pwrite) begin
                    assert (have_a && have_w && {dut.paddr,dut.pwdata,dut.pstrb,dut.pprot}==={ca,cd,cs,cp})
                        else $fatal(1,"write conversion");
                end else begin
                    assert (have_r && {dut.paddr,dut.pstrb,dut.pprot}==={cr,4'b0,cq})
                        else $fatal(1,"read conversion");
                end
                if(dut.penable && !dut.pready) begin stalls=stalls+1; waits=waits+1; end
                if(dut.penable && dut.pready) begin
                    assert (waits==(dut.psel[3]?WAITS:0)) else $fatal(1,"wait length");
                    if (dut.pwrite) begin
                        assert (!w_complete) else $fatal(1,"duplicate write");
                        w_complete=1;
                    end else begin
                        assert (!r_complete) else $fatal(1,"duplicate read");
                        r_complete=1;
                    end
                    waits=0; commits=commits+1;
                end
            end
            pending=|dut.psel && (!dut.penable || !dut.pready);
            last=payload; oldsel=dut.psel;
            if(bs) assert (bvalid && bresp===oldb) else $fatal(1,"B changed");
            if(rs) assert (rvalid && {rresp,rdata}===oldr) else $fatal(1,"R changed");
            bs=bvalid && !bready; rs=rvalid && !rready; oldb=bresp; oldr={rresp,rdata};
            if (have_a) assert(!awready) else $fatal(1,"AW overflow");
            if (have_w) assert(!wready) else $fatal(1,"W overflow");
            if (have_r) assert(!arready) else $fatal(1,"AR overflow");
            if (bvalid) assert (w_complete==mapped(ca)) else $fatal(1,"write completion");
            if (rvalid) assert (r_complete==mapped(cr)) else $fatal(1,"read completion");
            if (bvalid) assert(have_a && have_w) else $fatal(1,"orphan B");
            if (rvalid) assert(have_r) else $fatal(1,"orphan R");
            if (awvalid && awready) begin have_a=1; ca=awaddr; cp=awprot; end
            if (wvalid && wready) begin have_w=1; cd=wdata; cs=wstrb; end
            if (arvalid && arready) begin have_r=1; cr=araddr; cq=arprot; end
            if (bvalid && bready) begin w_complete=0; have_a=0; have_w=0; end
            if (rvalid && rready) begin r_complete=0; have_r=0; end
        end
    end
    task automatic check_tx(input [7:0] value,input integer div);
        integer n;
        reg [9:0] bits;
        begin
            bits={1'b1,value,1'b0};
            @(negedge tx);
            for(n=0;n<10;n=n+1) repeat(div) begin
                @(negedge clk);
                assert(tx===bits[n]) else $fatal(1,"TX bit %0d",n);
            end
        end
    endtask
    integer seed, i, idx, skew, delay_n, choice;
    reg [31:0] d;
    reg [3:0] s;
    initial begin #5000000; $fatal(1,"timeout"); end
    initial begin
        if ($test$plusargs("trace")) begin
            $dumpfile("results/system.vcd"); $dumpvars(0,system_tb);
        end
        if (!$value$plusargs("seed=%d",seed)) seed=731;
        $display("seed=%0d WAITS=%0d",seed,WAITS);
        i=$urandom(seed);
        reset_bus();
        bank_write(0,'h12345678,15,6,5);
        rd(B,'h12345678,0,8);
        bank_write(0,'hdeadbeef,5,-7,0);
        rd(B,32'h12ad56ef,0,1);
        for(i=0;i<16;i=i+1) begin
            bank_write(0,~model[0],i,0,0);
            rd(B,model[0],0,0);
        end
        $display("PASS skew, response stalls, all 16 masks and APB wait length");
        fork
            wr(B,42,15,0,0,20);
            rd(B,42,0,3);
        join
        send_aw(B,0);
        rd(B,42,0,0);
        send_w(88,15,0);
        get_b(0,0);
        model[0]=88;
        fork
            rd(B,88,0,22);
            begin repeat(3) @(negedge clk); bank_write(1,99,15,0,0); end
        join
        // Next request held through backpressure, response READY already asserted.
        fork
            begin send_aw(B,0); send_aw(B+4,0); end
            begin send_w(10,15,0); send_w(11,15,0); end
            begin get_b(0,7); bready=1; wait(bvalid); @(posedge clk); @(negedge clk); bready=0; nw=nw+1; end
        join
        model[0]=10; model[1]=11;
        rd(B,10,0,0); rd(B+4,11,0,0);
        $display("PASS concurrent channels, partial write bypass and queued VALID");
        wr(G+16384,1,15,3,0,2); rd(32'hfffffff0,0,3,2);
        wr(B+1,55,15,3,4,0); rd(B+2,0,3,0);
        wr(B+64,33,15,2,0,3); rd(B+64,0,2,0);
        rd(B,10,0,0);
        wr(G,0,15,2,0,0); rd(G+12,0,2,0);
        wr(T+8,0,15,2,0,0); rd(U+4,0,2,0);
        $display("PASS DECERR and SLVERR, no bank alias");
        gpio_in=32'hcafe1337;
        rd(G,gpio_in,0,3);
        wr(G+4,'hdeadbeef,10,0,0,0);
        wr(G+8,'hffff,3,0,-2,0);
        assert({gpio_out,gpio_dir}===64'hde00be000000ffff) else $fatal(1,"GPIO pins");
        rd(G+4,gpio_out,0,0); rd(G+8,gpio_dir,0,0);
        $display("PASS GPIO");
        wr(T,8,15,0,0,0); wr(T+4,5,1,0,0,0);
        repeat(7) begin assert(!irq) else $fatal(1,"early IRQ"); @(negedge clk); end
        assert(irq) else $fatal(1,"late IRQ");
        rd(T+8,0,0,0); rd(T+4,4,0,0);
        wr(T+12,1,1,0,0,0);
        assert(!irq) else $fatal(1,"clear");
        wr(T,20,15,0,0,0); wr(T+4,7,1,0,0,0);
        @(posedge irq); @(negedge clk);
        wr(T+12,1,1,0,0,0);
        assert(!irq) else $fatal(1,"periodic clear");
        repeat(15) @(negedge clk);
        assert(irq) else $fatal(1,"periodic IRQ");
        wr(T+4,0,1,0,0,0);
        $display("PASS timer one-shot and periodic IRQ");
        wr(U+12,3,3,2,0,0); rd(U+12,16,0,0);
        for(i=4;i<=16;i=i*2) begin
            wr(U+12,i,3,0,0,0);
            fork
                check_tx(8'ha5+i,i);
                begin wr(U,'ha5+i,1,0,0,0); wr(U,66,1,2,0,0); end
            join
            repeat(5) @(negedge clk);
            rd(U+8,2,0,0); rd(U+4,'ha5+i,0,4); rd(U+8,0,0,0);
        end
        wr(U,12,1,0,0,0); repeat(165) @(negedge clk);
        wr(U,13,1,0,0,0); repeat(165) @(negedge clk);
        rd(U+8,10,0,0); rd(U+4,12,0,0);
        loopback=0; pin=0; repeat(157) @(negedge clk); pin=1;
        repeat(25) @(negedge clk);
        rd(U+8,12,0,0); wr(U+8,12,1,0,0,0); rd(U+8,0,0,0);
        $display("PASS UART serial timing, loopback, busy, framing and overrun");
        send_w(1,15,0); reset_bus();
        send_aw(B,0); reset_bus();
        fork send_aw(B,0); send_w(123,15,0); join
        wait(dut.penable); @(negedge clk); reset_bus();
        send_ar(B); wait(rvalid); @(negedge clk); reset_bus();
        fork send_aw(G+4,0); send_w(456,15,0); join
        wait(bvalid); @(negedge clk); reset_bus();
        rd(B,0,0,0); rd(G+4,0,0,0);
        $display("PASS reset with AW only, W only, access, stalled R and B");
        for(i=0;i<1000;i=i+1) begin
            idx=$urandom_range(15,0); d=$urandom; s=$urandom_range(15,0);
            skew=$urandom_range(12,0); skew=skew-6;
            delay_n=$urandom_range(6,0); choice=$urandom_range(1,0);
            if(choice) bank_write(idx,d,s,skew,delay_n);
            else rd(B+idx*4,model[idx],0,delay_n);
        end
        for(i=0;i<16;i=i+1) rd(B+i*4,model[i],0,0);
        $display("PASS 1000 randomized bank operations and final sweep");
        $display("DONE writes=%0d reads=%0d APB_completions=%0d wait_cycles=%0d",nw,nr,commits,stalls);
        $finish;
    end
endmodule
