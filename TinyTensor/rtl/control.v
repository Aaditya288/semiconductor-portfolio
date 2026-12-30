`timescale 1ns/1ps
// count is the zero-based index of the next compute edge.
module control #(parameter [5:0] LAST=6'd9)
    (input clk, rst, start, output load,
     output reg busy, done, output reg [5:0] count);
    assign load = start && !busy && !rst;
    always @(posedge clk) begin
        if (rst) begin
            busy <= 0;
            done <= 0;
            count <= 0;
        end else begin
            done <= 0;
            if (load) begin
                busy <= 1;
                count <= 0;
            end else if (busy) begin
                if (count == LAST) begin
                    busy <= 0;
                    done <= 1;
                end else count <= count + 1'b1;
            end
        end
    end
endmodule
