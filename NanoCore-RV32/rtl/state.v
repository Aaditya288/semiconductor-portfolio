module program_counter(input clk,reset,enable,input [31:0] d,output reg [31:0] q);
    always @(posedge clk)
        if (reset) q<=0;
        else if (enable) q<=d;
endmodule

module regfile(input clk,reset,we,input [4:0] rd,input [31:0] wd,
               input [4:0] rs1,rs2,output [31:0] a,b);
    wire [31:0] regs[0:31];
    assign regs[0]=32'b0;
    genvar n;
    generate for (n=1;n<32;n=n+1) begin: bank
        reg [31:0] value;
        always @(posedge clk)
            if (reset) value<=0;
            else if (we && rd==n) value<=wd;
        assign regs[n]=value;
    end endgenerate
    assign a = regs[rs1];
    assign b = regs[rs2];
endmodule

module imem #(parameter IMAGE="programs/fibonacci.hex")
             (input [31:0] addr, output [31:0] data);
    reg [31:0] words[0:255];
    initial $readmemh(IMAGE,words);
    assign data=words[addr[9:2]];
endmodule

module dmem(input clk,we,input [31:0] addr,wd,output [31:0] data);
    reg [31:0] words[0:255];
    always @(posedge clk) if (we) words[addr[9:2]]<=wd;
    assign data=words[addr[9:2]];
endmodule
