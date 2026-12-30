`timescale 1ns/1ps
module tinytensor(input clk, rst, start, input [127:0] a, b,
                  output busy, done, output [511:0] c);
    wire load;
    wire [5:0] count;
    wire [31:0] left, top;
    control ctrl(clk, rst, start, load, busy, done, count);
    skew inputs_q(clk, rst, load, busy, a, b, left, top);
    mesh array_q(clk, rst | load, busy, left, top, c);
endmodule
