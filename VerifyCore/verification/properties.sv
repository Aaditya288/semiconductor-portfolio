// Bound to the clean DUT during the Verilator run.
module properties(input logic clk,rst,valid,ready,wr,busy,done,error,irq,start,invalid,
 input logic [1:0] state,input logic [6:0] left,
 input logic [31:0] addr,payload,sp,dp,cfg,len,src,dst);
 default clocking cb @(posedge clk); endclocking
 reset_bus: assert property (rst |-> !valid && !wr && !irq);
 reset_state: assert property (rst |=> !busy && !error && !done && left==0);
 idle_step: assert property (disable iff (rst) state==0 |=> state==($past(start && !invalid)?1:0));
 read_step: assert property (disable iff (rst) state==1 && ready |=> state==2);
 wait_step: assert property (disable iff (rst) valid && !ready |=> valid && $stable({state,wr,addr,payload,left}));
 write_step: assert property (disable iff (rst) wr && ready |=> left==$past(left)-1 &&
    sp==$past(sp)+4 && dp==$past(dp)+4 && state==($past(left)==1?0:1) && done==($past(left)==1));
 authorization: assert property (disable iff (rst) wr |-> state==2 && busy && left>0 && !invalid && addr==dp);
 count: assert property (disable iff (rst) busy |-> left>0 && left<=64 && !done && !error);
 launch: assert property (disable iff (rst) start && !invalid |=> left==$past(len[6:0]) && sp==$past(src) && dp==$past(dst));
 interrupt: assert property (disable iff (rst) 1'b1 |=> irq==$past(wr && ready && left==1 && cfg[0]));
endmodule
bind dma properties p(.*);
