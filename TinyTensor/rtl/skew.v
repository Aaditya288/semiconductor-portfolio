`timescale 1ns/1ps
// Lane i shifts i zeros before its four elements. Low byte exits first.
module skew(input clk, rst, load, step,
            input [127:0] a, b, output [31:0] left, top);
    genvar i;
    generate for (i=0; i<4; i=i+1) begin: lane
        reg [31+8*i:0] row, col;
        always @(posedge clk) begin
            if (rst) begin
                row <= 0;
                col <= 0;
            end else if (load) begin
                row <= {a[32*i+:32], {8*i{1'b0}}};
                col <= {b[96+8*i+:8], b[64+8*i+:8],
                        b[32+8*i+:8], b[8*i+:8], {8*i{1'b0}}};
            end else if (step) begin
                row <= row >> 8;
                col <= col >> 8;
            end
        end
        assign left[8*i+:8] = row[7:0];
        assign top[8*i+:8] = col[7:0];
    end endgenerate
endmodule
