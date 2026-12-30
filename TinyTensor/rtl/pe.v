`timescale 1ns/1ps
module pe(input clk, clear, step,
          input signed [7:0] west, north,
          output reg signed [7:0] east, south,
          output reg signed [31:0] sum);
    wire signed [15:0] product = west * north;
    always @(posedge clk) begin
        if (clear) begin
            east <= 0;
            south <= 0;
            sum <= 0;
        end else if (step) begin
            east <= west;
            south <= north;
            sum <= sum + {{16{product[15]}}, product};
        end
    end
endmodule
