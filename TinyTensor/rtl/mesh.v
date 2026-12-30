`timescale 1ns/1ps
module mesh(input clk, clear, step, input [31:0] left, top,
            output [511:0] c);
    wire [7:0] h [0:3][0:4];
    wire [7:0] v [0:4][0:3];
    genvar i,j;
    generate for (i=0; i<4; i=i+1) begin: row
        assign h[i][0] = left[8*i+:8];
        assign v[0][i] = top[8*i+:8];
        for (j=0; j<4; j=j+1) begin: col
            pe u_pe(.clk(clk), .clear(clear), .step(step),
                    .west(h[i][j]), .north(v[i][j]),
                    .east(h[i][j+1]), .south(v[i+1][j]),
                    .sum(c[32*(4*i+j)+:32]));
        end
    end endgenerate
endmodule
