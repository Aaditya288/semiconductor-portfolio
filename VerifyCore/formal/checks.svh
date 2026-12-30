logic past_valid=0;
always @(posedge clk) begin
 past_valid<=1;
 if(!past_valid) assume(rst);
 if(rst) assert(!valid && !wr && !irq);
 if(past_valid) begin
   assert(state<=WR);
   assert(left<=64 && (busy==(left!=0)));
   assert(!(busy && (error || done)));
   if($past(rst)) begin
     assert(state==IDLE && !done && !error && !pulse && left==0);
     assert({src,dst,len,cfg,sp,dp,payload}==0);
   end else begin
     case($past(state))
       IDLE: assert(state==($past(start && !invalid)?RD:IDLE));
       RD: assert(state==($past(ready)?WR:RD));
       WR: assert(state==(!$past(ready)?WR:($past(left)==1?IDLE:RD)));
     endcase
     if($past(valid && !ready) && !rst)
       assert(valid && {wr,addr,payload}==$past({wr,addr,payload}));
     if(wr) begin
       assert($past(state==RD && ready) || $past(wr && !ready));
       assert(dp>=dst && {1'b0,dp}<de && !invalid);
     end
     if($past(wr && ready)) begin
       assert(left==$past(left)-1);
       assert(dp==$past(dp)+4 && sp==$past(sp)+4);
       assert(done==($past(left)==1));
     end
     assert(pulse==$past(wr && ready && left==1 && cfg[0]));
   end
 end
end
