// In-order pipeline with combinational memory reads. Stage prefixes d/x/m/w.
// Only valid bits require reset. Invalid payloads cannot change architectural state.
module pipeline(input clk,reset, input [31:0] insn,rdata,
                output [31:0] pc,addr,wdata, output we,fault,
                output [31:0] retire_pc,retire_insn,next_pc,wb,
                output valid,reg_we,stalled,flushed);
    reg dv,xv,mv,wv,halted;
    reg [31:0] di,dp,xi,xp,xa,xb,ximm;
    reg [4:0] xop;
    reg xwr,xload,xstore;
    reg [31:0] mi,mp,mresult,mb,mnext;
    reg mwr,mload,mstore,mbad;
    reg [31:0] wi,wp,wresult,wnext;
    reg wwr,wbad;

    // Decode and same-edge WB bypass for values leaving the pipeline.
    wire [4:0] dop;
    wire [31:0] dimm,ra,rb;
    wire dwr,dload,dstore,uses_a,uses_b;
    decoder decode(di,dop);
    immediate extend_imm(di,dimm);
    control ctrl(dop,dwr,dload,dstore,uses_a,uses_b);
    regfile rf(clk,reset,reg_we,wi[11:7],wb,di[19:15],di[24:20],ra,rb);
    wire [31:0] da = reg_we && wi[11:7]==di[19:15] ? wb : ra;
    wire [31:0] db = reg_we && wi[11:7]==di[24:20] ? wb : rb;

    // The youngest matching producer wins. An adjacent load inserts a bubble.
    wire can_m = mv && !mbad && mwr && !mload && mi[11:7]!=0;
    wire [31:0] a = can_m && mi[11:7]==xi[19:15] ? mresult :
                    reg_we && wi[11:7]==xi[19:15] ? wb : xa;
    wire [31:0] b = can_m && mi[11:7]==xi[24:20] ? mresult :
                    reg_we && wi[11:7]==xi[24:20] ? wb : xb;
    wire [31:0] y,npc;
    wire taken,bad;
    execute ex(xop,xp,a,b,ximm,y,npc,taken,bad);
    wire stop = xv && bad;
    assign flushed = !reset && xv && !bad && taken;
    assign stalled = !reset && !stop && xv && xload && xi[11:7]!=0 && dv &&
                   ((uses_a && xi[11:7]==di[19:15]) || (uses_b && xi[11:7]==di[24:20]));
    program_counter counter(clk,reset,!halted && !stop && !stalled,
                            flushed ? npc : pc+32'd4,pc);

    always @(posedge clk) begin
        if (reset) begin
            dv<=0; xv<=0; mv<=0; wv<=0; halted<=0;
        end else begin
            if (stop) halted<=1;
            if (stop || halted || flushed) begin
                dv<=0;
                xv<=0;
            end else if (stalled) begin
                xv<=0; // hold IF/ID and PC
            end else begin
                dv<=1; di<=insn; dp<=pc;
                xv<=dv; xi<=di; xp<=dp; xop<=dop; ximm<=dimm;
                xa<=da; xb<=db; xwr<=dwr; xload<=dload; xstore<=dstore;
            end
            // Drain older instructions even on a fault or redirect.
            mv<=xv; mi<=xi; mp<=xp; mresult<=y; mb<=b; mnext<=npc;
            mwr<=xwr; mload<=xload; mstore<=xstore; mbad<=bad;
            wv<=mv; wi<=mi; wp<=mp; wnext<=mnext; wbad<=mbad; wwr<=mwr;
            wresult<=mload ? rdata : mresult;
        end
    end
    assign addr=mresult;
    assign wdata=mb;
    assign we=!reset && mv && !mbad && mstore;
    assign valid=!reset && wv && !wbad;
    assign reg_we=valid && wwr && wi[11:7]!=0;
    assign fault=!reset && wv && wbad;
    assign retire_pc=wp;
    assign retire_insn=wi;
    assign next_pc=wnext;
    assign wb=wresult;
endmodule
