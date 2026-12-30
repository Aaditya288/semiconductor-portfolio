`timescale 1ns/1ps
module processor_tb;
    reg clk=0,reset=1;
    always #5 clk=~clk;
    wire [31:0] pc,addr,wdata,retire_pc,retire_insn,next_pc,wb;
    wire we,fault,valid,reg_we,stalled,flushed;
    nanocore dut(.*);
    string base,wave;
    integer fault_seen,ft,fs,n,ns,expect_fault,cycles,done,writes,stalls,flushes,i;
    reg [31:0] ep,ei,en,ew,ev,ea,ed,fp;
    reg [31:0] expected[0:31];
    initial begin
        if (!$value$plusargs("case=%s",base)) $fatal(1,"missing case");
        #1;
        $readmemh({"programs/",base,".hex"},dut.rom.words);
        if ($value$plusargs("wave=%s",wave)) begin
            $dumpfile(wave);
            $dumpvars(0,processor_tb);
        end
        ft=$fopen({"build/",base,".trace"},"r");
        fs=$fopen({"build/",base,".stores"},"r");
        $readmemh({"build/",base,".regs"},expected);
        if ($fscanf(ft,"%d %d %d %h",n,ns,expect_fault,fp)!=4) $fatal;
        repeat(2) @(negedge clk);
        reset=0;
        repeat(2) @(negedge clk);
        reset=1;
        @(negedge clk);
        if (pc!==0 || we!==0 || reg_we!==0 || valid!==0) $fatal(1,"reset");
`ifndef NETLIST
        for(i=0;i<32;i=i+1) if(dut.cpu.rf.regs[i]!==0) $fatal(1,"reset x%0d",i);
`endif
        reset=0;
        cycles=0; done=0; writes=0; stalls=0; flushes=0;
        forever begin
            @(posedge clk);
            cycles=cycles+1;
            if(cycles>4000) $fatal(1,"timeout");
            if(^{valid,we,reg_we,fault,stalled,flushed}===1'bx) $fatal(1,"unknown control");
            stalls=stalls+stalled;
            flushes=flushes+flushed;
            if(we) begin
                if($fscanf(fs,"%h %h",ea,ed)!=2 || ea!==addr || ed!==wdata)
                    $fatal(1,"store %0d got %h=%h",writes,addr,wdata);
                writes=writes+1;
                fork
                    begin #1; if(dut.ram.words[ea>>2]!==ed) $fatal(1,"RAM write"); end
                join_none
            end
            if(reg_we && !valid) $fatal(1,"write on bubble");
            if(valid) begin
                if($fscanf(ft,"%h %h %h %h %h",ep,ei,en,ew,ev)!=5) $fatal(1,"extra retirement");
                if(ep!==retire_pc || ei!==retire_insn || en!==next_pc ||
                   ew[0]!==reg_we || (reg_we && ev!==wb))
                    $fatal(1,"step %0d got %h %h %h %b %h expected %h %h %h %b %h",
                        done,retire_pc,retire_insn,next_pc,reg_we,wb,ep,ei,en,ew[0],ev);
                done=done+1;
            end
            if(fault && (!expect_fault || retire_pc!==fp || valid || we)) $fatal(1,"fault");
            if(fault || (done==n && !expect_fault)) begin
                fault_seen=fault;
                #2;
                if(done!=n || writes!=ns) $fatal(1,"event count");
`ifndef NETLIST
                for(i=0;i<32;i=i+1)
                    if(dut.cpu.rf.regs[i]!==expected[i]) $fatal(1,"x%0d",i);
`endif
                $display("PASS %s retire=%0d cycles=%0d stores=%0d stalls=%0d flushes=%0d fault=%0d",
                          base,done,cycles,writes,stalls,flushes,fault_seen);
                $finish;
            end
        end
    end
endmodule
