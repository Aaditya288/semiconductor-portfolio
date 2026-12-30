module nanocore #(parameter IMAGE="programs/fibonacci.hex")
    (input clk,reset,output [31:0] pc,addr,wdata,output we,fault,
     output [31:0] retire_pc,retire_insn,next_pc,wb,
     output valid,reg_we,stalled,flushed);
    wire [31:0] insn,rdata;
    imem #(IMAGE) rom(pc,insn);
    dmem ram(clk,we,addr,wdata,rdata);
`ifdef PIPELINE
    pipeline cpu(clk,reset,insn,rdata,pc,addr,wdata,we,fault,
`else
    core cpu(clk,reset,insn,rdata,pc,addr,wdata,we,fault,
`endif
        retire_pc,retire_insn,next_pc,wb,valid,reg_we,stalled,flushed);
endmodule
