module dma(
 input logic clk, rst, we,
 input logic [2:0] regno,
 input logic [31:0] wdata,
 output logic [31:0] rdata,
 output logic valid, wr,
 output logic [31:0] addr, payload,
 input logic ready,
 input logic [31:0] mem_data,
 output logic busy, done, error, irq, start
);
 localparam logic [1:0] IDLE=0, RD=1, WR=2;
 logic [1:0] state;
 logic [31:0] src,dst,len,cfg,sp,dp;
 logic [6:0] left;
 // Exclusive endpoints, widened before addition. Only lengths <=64 are legal.
 wire [32:0] bytes = {24'b0,len[6:0],2'b00};
 wire [32:0] se = {1'b0,src}+bytes;
 wire [32:0] de = {1'b0,dst}+bytes;
 wire invalid = len==0 || len>64 || cfg>1 || |src[1:0] || |dst[1:0] ||
                se>4096 || de>4096 || (se>{1'b0,dst} && de>{1'b0,src});
 logic pulse;
 assign busy = state!=IDLE;
 assign start = !rst && !busy && we && regno==4 && wdata[0];
 assign valid = busy && !rst;
 assign wr = valid && state==WR;
 assign addr = state==WR ? dp : sp;
 assign irq = pulse && !rst;
 always_comb begin
   case(regno)
    0:rdata=src;
    1:rdata=dst;
    2:rdata=len;
    3:rdata=cfg;
    5:rdata={29'b0,error,done,busy};
    default:rdata=0;
   endcase
 end
 always_ff @(posedge clk) begin
   if(rst) begin
     state<=IDLE; src<=0; dst<=0; len<=0; cfg<=0;
     sp<=0; dp<=0; left<=0; payload<=0;
     pulse<=0; done<=0; error<=0;
   end else begin
     pulse<=0;
     case(state)
       IDLE: if(we) case(regno)
         0:src<=wdata;
         1:dst<=wdata;
         2:len<=wdata;
         3:cfg<=wdata;
         4:if(start) begin
           done<=0; error<=invalid;
           if(!invalid) begin
             state<=RD; sp<=src; dp<=dst; left<=len[6:0];
           end
         end
         default:;
       endcase
       RD: if(ready) begin
         payload<=mem_data;
         state<=WR;
       end
       WR: if(!ready) dp<=dp+4; else if(ready) begin
         sp<=sp+4; dp<=dp+4; left<=left-1;
         if(left==1) begin
           state<=IDLE; done<=1; pulse<=cfg[0];
         end else state<=RD;
       end
       default:state<=IDLE;
     endcase
   end
 end
`ifdef FORMAL
 `include "formal/checks.svh"
`endif
endmodule
