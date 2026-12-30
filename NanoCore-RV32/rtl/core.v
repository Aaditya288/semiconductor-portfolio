// Memory interface plus retirement signals sampled immediately before rising edge.
module core(input clk,reset, input [31:0] insn,rdata,
            output [31:0] pc,addr,wdata, output we,fault,
            output [31:0] retire_pc,retire_insn,next_pc,wb,
            output valid,reg_we,stalled,flushed);
    wire [4:0] op;
    wire [31:0] imm,a;
    wire wr,load,store,taken,bad;
    program_counter counter(clk,reset,!bad,next_pc,pc);
    decoder decode(insn,op);
    immediate extend_imm(insn,imm);
    control ctrl(op,wr,load,store,,);
    regfile rf(clk,reset,reg_we,insn[11:7],wb,insn[19:15],insn[24:20],a,wdata);
    execute ex(op,pc,a,wdata,imm,addr,next_pc,taken,bad);
    assign fault = !reset && bad;
    assign valid = !reset && !bad;
    assign we = valid && store;
    assign reg_we = valid && wr && insn[11:7]!=0;
    assign wb = load ? rdata : addr;
    assign retire_pc = pc;
    assign retire_insn = insn;
    assign stalled = 0;
    assign flushed = 0;
endmodule
