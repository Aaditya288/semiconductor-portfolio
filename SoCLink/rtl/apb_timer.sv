module apb_timer(
    input wire clk, resetn, sel, penable, pwrite,
    input wire [11:0] off,
    input wire [31:0] pwdata, lanes,
    output reg [31:0] data,
    output reg err,
    output wire irq
);
    reg [31:0] reload, count;
    reg run, periodic, irq_en, pending;
    assign irq = pending && irq_en;
    wire wr = sel && penable && pwrite && !err;
    always @* begin
        err = 0;
        case (off)
            0: data = reload;
            4: data = {29'b0,irq_en,periodic,run};
            8: begin data = count; err = pwrite; end
            12: data = {31'b0,pending};
            default: begin data = 0; err = 1; end
        endcase
    end
    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            reload <= 0; count <= 0; run <= 0;
            periodic <= 0; irq_en <= 0; pending <= 0;
        end else begin
            if (wr && off==0) reload <= (reload & ~lanes) | (pwdata & lanes);
            if (wr && off==12 && lanes[0] && pwdata[0]) pending <= 0;
            // Control writes restart the counter. Expiration wins over W1C.
            if (wr && off==4 && lanes[0]) begin
                {irq_en,periodic,run} <= pwdata[2:0];
                count <= reload;
            end else if (run) begin
                if (count > 1) count <= count - 1'b1;
                else begin
                    pending <= 1;
                    run <= periodic;
                    count <= periodic ? reload : 0;
                end
            end
        end
    end
endmodule
