`timescale 1ns/1ps
`define CHECK(expr) if ((expr)!==1'b1) $fatal(1,"line %0d",`__LINE__)
module alu_tb;
    reg [31:0] a,b; reg [4:0] op; wire [31:0] y;
    alu dut(.*);
    initial begin
        a=-1;b=1;op=0;#1; `CHECK(y==0);
        op=6;#1; `CHECK(y==32'h7fffffff);
        op=7;#1; `CHECK(y==1);
        op=5;b=32;#1; `CHECK(y==a);
    end
endmodule
module decoder_tb;
    reg [31:0] insn; wire [4:0] op;
    decoder dut(.*);
    initial begin
        insn=32'h40000033;#1; `CHECK(op==1);
        insn=32'h02000033;#1; `CHECK(op==16);
        insn=32'h00001067;#1; `CHECK(op==16);
    end
endmodule
module immediate_tb;
    reg [31:0] i; wire [31:0] imm;
    immediate dut(.*);
    initial begin
        i=32'h80000013;#1; `CHECK(imm==32'hfffff800);
        i=32'hfe000ee3;#1; `CHECK(imm==32'hfffffffc);
        i=32'hffdff06f;#1; `CHECK(imm==32'hfffffffc);
        i=32'h0010006f;#1; `CHECK(imm==2048);
    end
endmodule
module control_tb;
    reg [4:0] op; wire write_rd,load,store,use_a,use_b;
    control dut(.*);
    initial begin
        op=9;#1; `CHECK({write_rd,load,store,use_a,use_b}==5'b11010);
        op=10;#1; `CHECK({write_rd,load,store,use_a,use_b}==5'b00111);
        op=16;#1; `CHECK(!(write_rd|load|store));
    end
endmodule
module branch_tb;
    reg [4:0] op; wire taken; wire [31:0] target;
    branch_unit dut(op,32'd16,32'd9,32'd9,-32'd4,taken,target);
    initial begin
        op=11;#1; `CHECK(taken && target==12);
        op=12;#1; `CHECK(!taken);
        op=15;#1; `CHECK(taken && target==4);
    end
endmodule
module execute_tb;
    reg [4:0] op; wire [31:0] y,npc; wire t,f;
    execute dut(op,32'd8,32'd2,0,32'd4,y,npc,t,f);
    initial begin
        op=9;#1; `CHECK(f && y==6);
        op=14;#1; `CHECK(!f && y==12 && npc==12);
    end
endmodule
module pc_tb;
    reg clk=0,reset=1,enable=1; wire [31:0] q;
    program_counter dut(clk,reset,enable,32'd16,q);
    initial begin
        #1 clk=1;#1; `CHECK(q==0);
        clk=0;reset=0;enable=0;#1 clk=1;#1; `CHECK(q==0);
        clk=0;enable=1;#1 clk=1;#1; `CHECK(q==16);
    end
endmodule
module regfile_tb;
    reg clk=0,reset=1; reg [4:0] rd=0; wire [31:0] a,b;
    regfile dut(clk,reset,1'b1,rd,32'd88,5'd0,5'd31,a,b);
    initial begin
        #1 clk=1;#1; `CHECK(b==0);
        clk=0;reset=0;#1 clk=1;#1; `CHECK(a==0);
        clk=0;rd=31;#1 clk=1;#1; `CHECK(b==88 && a==0);
    end
endmodule
module imem_tb;
    wire [31:0] data;
    imem dut(32'd4,data);
    initial begin #1; `CHECK(data==32'h00100113); end
endmodule
module dmem_tb;
    reg clk=0,we=1; reg [31:0] wd=55; wire [31:0] data;
    dmem dut(clk,we,32'd1020,wd,data);
    initial begin
        #1 clk=1;#1; `CHECK(data==55);
        clk=0;we=0;wd=0;#1 clk=1;#1; `CHECK(data==55);
    end
endmodule
