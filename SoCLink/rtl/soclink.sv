module soclink #(parameter integer WAITS=2)(
    input wire clk, resetn,
    input wire [31:0] awaddr, wdata, araddr,
    input wire [2:0] awprot, arprot,
    input wire [3:0] wstrb,
    input wire awvalid, wvalid, arvalid, bready, rready,
    output wire awready, wready, arready,
    output wire bvalid, rvalid,
    output wire [1:0] bresp, rresp,
    output wire [31:0] rdata,
    input wire [31:0] gpio_in,
    output wire [31:0] gpio_out, gpio_dir,
    output wire irq, tx,
    input wire rx
);
    wire [31:0] paddr, pwdata, prdata;
    wire [3:0] psel, pstrb;
    wire [2:0] pprot;
    wire pwrite, penable, pready, pslverr;
    bridge bus(.*);
    wire [11:0] off = paddr[11:0];
    wire [31:0] lanes = {{8{pstrb[3]}},{8{pstrb[2]}},{8{pstrb[1]}},{8{pstrb[0]}}};
    wire [31:0] gd, td, ud, bd;
    wire ge, te, ue, be, ready;
    apb_gpio gpio(.sel(psel[0]), .data(gd), .err(ge), .*);
    apb_timer timer0(.sel(psel[1]), .data(td), .err(te), .*);
    apb_uart uart(.sel(psel[2]), .data(ud), .err(ue), .*);
    apb_bank #(.WAITS(WAITS)) bank(.sel(psel[3]), .data(bd), .err(be), .*);
    assign pready = !psel[3] || ready;
    assign prdata = psel[0] ? gd : psel[1] ? td : psel[2] ? ud : bd;
    assign pslverr = penable && pready && |(psel & {be,ue,te,ge});
endmodule
