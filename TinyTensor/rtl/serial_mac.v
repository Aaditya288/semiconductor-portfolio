`timescale 1ns/1ps
module serial_mac(input clk, rst, start, input [127:0] a, b,
                  output busy, done, output reg [511:0] c);
    wire load;
    wire [5:0] count;
    control #(.LAST(6'd63)) ctrl(clk,rst,start,load,busy,done,count);
    // count = {row, column, reduction index}, two bits each.
    reg [127:0] aq, bq;
    reg signed [31:0] acc;
    wire signed [7:0] x = aq[8*{count[5:4],count[1:0]}+:8];
    wire signed [7:0] y = bq[8*{count[1:0],count[3:2]}+:8];
    wire signed [15:0] prod = x*y;
    wire signed [31:0] next_sum = acc + {{16{prod[15]}},prod};
    always @(posedge clk) begin
        if (rst || load) begin
            aq <= rst ? 0 : a;
            bq <= rst ? 0 : b;
            acc <= 0;
            c <= 0;
        end else if (busy) begin
            if (count[1:0] == 3) begin
                c[32*count[5:2]+:32] <= next_sum;
                acc <= 0;
            end else acc <= next_sum;
        end
    end
endmodule
