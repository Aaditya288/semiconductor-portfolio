# One substitution per compiled variant. Never edit the production source.
faults={
 'count':("left<=len[6:0];","left<=len[6:0]+1;","Loads one extra word","COUNT"),
 'stride':("dp<=dp+4","dp<=dp+8","Skips every second destination word","ADDRESS"),
 'irq':("pulse<=cfg[0]","pulse<=0","Drops enabled completion pulse","IRQ"),
 'reset':("if(rst) begin","if(rst && state!==WR) begin","Ignores reset while writing","FSM"),
 'bitflip':("payload<=mem_data;","payload<=mem_data^1;","Flips the low bit in the staging register","DATA"),
 'stall':("WR: if(ready)","WR: if(!ready) dp<=dp+4; else if(ready)","Moves address before acceptance","STABILITY"),
 'early':("if(left==1)","if(left<=2)","Stops with one word outstanding on multiword copies","FSM")
}
