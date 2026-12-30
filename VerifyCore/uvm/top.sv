`include "verification/bus.sv"
package vc_pkg;
 import uvm_pkg::*;
 `include "uvm_macros.svh"
 class item extends uvm_sequence_item;
   `uvm_object_utils(item)
   rand bit [31:0] s,d,n;
   rand bit en;
   constraint legal { s inside {[0:1020]}; d inside {[2048:3068]};
                      s[1:0]==0; d[1:0]==0; n inside {[1:64]}; }
   bit write,finish,intr,fail;
   bit [31:0] a,data;
   function new(string name="item"); super.new(name); endfunction
 endclass
 class copies extends uvm_sequence #(item);
   `uvm_object_utils(copies)
   function new(string name="copies"); super.new(name); endfunction
   task body();
     item t;
     for(int i=0;i<12;i++) begin
       t=item::type_id::create("t");
       start_item(t);
       if(t.randomize()==0) `uvm_fatal("RAND","solver failed")
       if(i<6) begin t.n=i<2?1:i<4?64:7; t.en=i[0]; end
       finish_item(t);
     end
   endtask
 endclass
 class driver extends uvm_driver #(item);
   `uvm_component_utils(driver)
   virtual bus_if v;
   function new(string name,uvm_component p); super.new(name,p); endfunction
   task put(bit [2:0] r, bit [31:0] x);
     @(negedge v.clk); v.we=1; v.regno=r; v.wdata=x;
   endtask
   task run_phase(uvm_phase phase);
     item t;
     if(!uvm_config_db#(virtual bus_if)::get(this,"","bus",v)) `uvm_fatal("BUS","missing")
     wait(!v.rst);
     forever begin
       seq_item_port.get_next_item(t);
       put(0,t.s); put(1,t.d); put(2,t.n); put(3,{31'b0,t.en}); put(4,1);
       @(negedge v.clk); v.we=0;
       while(v.busy) @(negedge v.clk);
       @(negedge v.clk);
       seq_item_port.item_done();
     end
   endtask
 endclass
 class monitor extends uvm_monitor;
   `uvm_component_utils(monitor)
   uvm_analysis_port #(item) ap;
   virtual bus_if v;
   function new(string name,uvm_component p); super.new(name,p); ap=new("ap",this); endfunction
   task run_phase(uvm_phase phase);
     bit [31:0] csr[0:3];
     bit active=0;
     item t;
     if(!uvm_config_db#(virtual bus_if)::get(this,"","bus",v)) `uvm_fatal("BUS","missing")
     forever begin
       @(posedge v.clk);
       if(v.rst) active=0;
       else begin
         if(v.we && v.regno<4) csr[v.regno[1:0]]=v.wdata;
         if(v.start) active=1;
         if(active && !v.start && ((v.valid && v.ready)||v.done||v.error)) begin
           t=item::type_id::create("obs");
           t.s=csr[0]; t.d=csr[1]; t.n=csr[2]; t.en=csr[3][0];
           t.finish=v.done||v.error; t.fail=v.error; t.intr=v.irq;
           t.write=v.wr; t.a=v.addr; t.data=v.wr?v.payload:v.mem_data;
           ap.write(t);
           if(t.finish) active=0;
         end
       end
     end
   endtask
 endclass
 class scoreboard extends uvm_subscriber #(item);
   `uvm_component_utils(scoreboard)
   int unsigned i,completed;
   bit pending;
   bit [31:0] saved;
   function new(string name,uvm_component p); super.new(name,p); endfunction
   function void write(item t);
     if(t.finish) begin
       if(t.fail || pending || i!=t.n || t.intr!=t.en) `uvm_error("END","count/status")
       completed++; i=0; pending=0;
       `uvm_info("COPY",$sformatf("src=%h dst=%h words=%0d irq=%b",t.s,t.d,t.n,t.intr),UVM_LOW)
     end else begin
       if(t.write!=pending || t.a!=(pending?t.d:t.s)+4*i || i>=t.n) `uvm_error("BUS","ordering/address")
       if(pending) begin
         if(saved!=t.data) `uvm_error("DATA","payload mismatch")
         i++;
       end else saved=t.data;
       pending=!pending;
     end
   endfunction
   function void check_phase(uvm_phase phase);
     if(completed!=12) `uvm_error("TOTAL","expected 12 completions")
   endfunction
 endclass
 class coverage extends uvm_subscriber #(item);
   `uvm_component_utils(coverage)
   int hits[0:2][0:1];
   function new(string name,uvm_component p); super.new(name,p); endfunction
   function void write(item t);
     if(t.finish) hits[t.n==1?0:t.n==64?2:1][t.intr]++;
   endfunction
   function void report_phase(uvm_phase phase);
     foreach(hits[i,j]) `uvm_info("BIN",$sformatf("size=%0d irq=%0d hits=%0d",i,j,hits[i][j]),UVM_LOW)
   endfunction
 endclass
 class sequencer extends uvm_sequencer #(item);
   `uvm_component_utils(sequencer)
   function new(string name,uvm_component p); super.new(name,p); endfunction
 endclass
 class agent extends uvm_agent;
   `uvm_component_utils(agent)
   sequencer sq; driver dr; monitor mon;
   function new(string name,uvm_component p); super.new(name,p); endfunction
   function void build_phase(uvm_phase phase);
     sq=sequencer::type_id::create("sq",this);
     dr=driver::type_id::create("dr",this);
     mon=monitor::type_id::create("mon",this);
   endfunction
   function void connect_phase(uvm_phase phase);
     dr.seq_item_port.connect(sq.seq_item_export);
   endfunction
 endclass
 class env extends uvm_env;
   `uvm_component_utils(env)
   agent a; scoreboard sb; coverage cov;
   function new(string name,uvm_component p); super.new(name,p); endfunction
   function void build_phase(uvm_phase phase);
     a=agent::type_id::create("a",this);
     sb=scoreboard::type_id::create("sb",this);
     cov=coverage::type_id::create("cov",this);
   endfunction
   function void connect_phase(uvm_phase phase);
     a.mon.ap.connect(sb.analysis_export); a.mon.ap.connect(cov.analysis_export);
   endfunction
 endclass
 class smoke extends uvm_test;
   `uvm_component_utils(smoke)
   env e;
   function new(string name,uvm_component p); super.new(name,p); endfunction
   function void build_phase(uvm_phase phase); e=env::type_id::create("e",this); endfunction
   task run_phase(uvm_phase phase);
     copies seq;
     phase.raise_objection(this);
     seq=copies::type_id::create("seq"); seq.start(e.a.sq);
     phase.drop_objection(this);
   endtask
 endclass
endpackage
module top;
 import uvm_pkg::*; import vc_pkg::*;
 bit clk;
 always #5 clk=~clk;
 bus_if b(clk);
 `CONNECT_DMA(b);
 logic [31:0] mem[0:1023];
 int tick;
 assign b.mem_data=mem[b.addr[11:2]];
 assign b.ready=tick%3!=0;
 always @(posedge clk) begin
   tick<=tick+1;
   if(b.valid && b.ready && b.wr) mem[b.addr[11:2]]<=b.payload;
 end
 initial begin
   for(int i=0;i<1024;i++) mem[i]=32'h55ac9012^i;
   b.rst=1; b.we=0;
   repeat(3) @(negedge clk); b.rst=0;
 end
 initial begin
   uvm_config_db#(virtual bus_if)::set(null,"*","bus",b);
   run_test("smoke");
 end
 initial #100000 $fatal(1,"timeout");
endmodule
