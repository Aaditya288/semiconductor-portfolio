module apb_gpio(
    input wire clk, resetn, sel, penable, pwrite,
    input wire [11:0] off,
    input wire [31:0] pwdata, lanes,
    output reg [31:0] data,
    output reg err,
    input wire [31:0] gpio_in,
    output reg [31:0] gpio_out, gpio_dir
);
    always @* begin
        err = 0;
        case (off)
            0: begin data = gpio_in; err = pwrite; end
            4: data = gpio_out;
            8: data = gpio_dir;
            default: begin data = 0; err = 1; end
        endcase
    end
    always @(posedge clk or negedge resetn)
        if (!resetn) begin gpio_out <= 0; gpio_dir <= 0; end
        else if (sel && penable && pwrite && !err) begin
            if (off == 4) gpio_out <= (gpio_out & ~lanes) | (pwdata & lanes);
            if (off == 8) gpio_dir <= (gpio_dir & ~lanes) | (pwdata & lanes);
        end
endmodule
