module apb_bank #(parameter integer WAITS=2)(
    input wire clk, resetn, sel, penable, pwrite,
    input wire [11:0] off,
    input wire [31:0] pwdata, lanes,
    output reg [31:0] data,
    output reg err,
    output wire ready
);
    localparam N = WAITS < 2 ? 1 : $clog2(WAITS+1);
    reg [N-1:0] left;
    reg [31:0] words [0:15];
    integer i;
    assign ready = left == 0;
    always @* begin
        err = |off[11:6];
        data = words[off[5:2]];
    end
    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            left <= 0;
            for (i=0; i<16; i=i+1) words[i] <= 0;
        end else if (sel) begin
            if (!penable) left <= WAITS[N-1:0];
            else if (!ready) left <= left - 1'b1;
            else if (pwrite && !err)
                words[off[5:2]] <= (data & ~lanes) | (pwdata & lanes);
        end
    end
endmodule
