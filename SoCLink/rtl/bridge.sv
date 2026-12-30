// Each full bit stays high through APB completion. The response then owns the slot.
module bridge(
    input wire clk, resetn,
    input wire [31:0] awaddr, wdata, araddr,
    input wire [2:0] awprot, arprot,
    input wire [3:0] wstrb,
    input wire awvalid, wvalid, arvalid, bready, rready,
    output wire awready, wready, arready,
    output reg bvalid, rvalid,
    output reg [1:0] bresp, rresp,
    output reg [31:0] rdata,
    output reg [31:0] paddr,
    output reg [2:0] pprot,
    output reg pwrite,
    output wire [31:0] pwdata,
    output wire [3:0] pstrb, psel,
    output wire penable,
    input wire pready, pslverr,
    input wire [31:0] prdata
);
    localparam IDLE=0, SETUP=1, ACCESS=2;
    reg [1:0] state;
    reg af, wf, rf;
    reg [31:0] wa, wd, ra;
    reg [2:0] wp, rp;
    reg [3:0] mask;
    assign awready = resetn && !af && !bvalid;
    assign wready  = resetn && !wf && !bvalid;
    assign arready = resetn && !rf && !rvalid;
    assign pwdata = pwrite ? wd : 0;
    assign pstrb = pwrite ? mask : 0;
    assign psel = state == IDLE ? 4'b0 : (4'b0001 << paddr[13:12]);
    assign penable = state == ACCESS;

    wire choose_w = af && wf;
    wire [31:0] addr = choose_w ? wa : ra;
    wire miss = addr[31:14] != 18'h10000 || |addr[1:0];

    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            state <= IDLE;
            af <= 0; wf <= 0; rf <= 0;
            bvalid <= 0; rvalid <= 0;
            bresp <= 0; rresp <= 0; rdata <= 0;
            paddr <= 0; pwrite <= 0; pprot <= 0;
            wa <= 0; wd <= 0; ra <= 0; wp <= 0; rp <= 0; mask <= 0;
        end else begin
            if (awready && awvalid) begin af <= 1; wa <= awaddr; wp <= awprot; end
            if (wready && wvalid) begin wf <= 1; wd <= wdata; mask <= wstrb; end
            if (arready && arvalid) begin rf <= 1; ra <= araddr; rp <= arprot; end
            if (bready) bvalid <= 0;
            if (rready) rvalid <= 0;
            case (state)
                IDLE: if (choose_w || rf) begin
                    if (miss) begin
                        if (choose_w) begin
                            af <= 0; wf <= 0; bvalid <= 1; bresp <= 3;
                        end else begin
                            rf <= 0; rvalid <= 1; rresp <= 3; rdata <= 0;
                        end
                    end else begin
                        paddr <= addr;
                        pprot <= choose_w ? wp : rp;
                        pwrite <= choose_w;
                        state <= SETUP;
                    end
                end
                SETUP: state <= ACCESS;
                ACCESS: if (pready) begin
                    if (pwrite) begin
                        af <= 0; wf <= 0; bvalid <= 1;
                        bresp <= pslverr ? 2 : 0;
                    end else begin
                        rf <= 0; rvalid <= 1; rresp <= pslverr ? 2 : 0;
                        rdata <= pslverr ? 0 : prdata;
                    end
                    state <= IDLE;
                end
                default: state <= IDLE;
            endcase
        end
    end
endmodule
