// One request handshake, one completion pulse. Upstream always accepts done.
module rv_adapter(
    input wire req, store,
    input wire [31:0] address, value,
    input wire [3:0] bytes,
    output wire accept,
    output reg done, fault,
    output reg [31:0] result,
    input wire clk, resetn,
    output reg [31:0] awaddr, wdata, araddr,
    output reg [2:0] awprot, arprot,
    output reg [3:0] wstrb,
    output reg awvalid, wvalid, arvalid, bready, rready,
    input wire awready, wready, arready, bvalid, rvalid,
    input wire [1:0] bresp, rresp,
    input wire [31:0] rdata
);
    reg active;
    assign accept = resetn && !active;
    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            active <= 0; done <= 0; fault <= 0; result <= 0;
            awvalid <= 0; wvalid <= 0; arvalid <= 0;
            bready <= 0; rready <= 0;
            awaddr <= 0; araddr <= 0; awprot <= 0; arprot <= 0;
            wdata <= 0; wstrb <= 0;
        end else begin
            done <= 0;
            if (accept && req) begin
                active <= 1;
                awaddr <= address; araddr <= address;
                wdata <= value; wstrb <= bytes;
                awvalid <= store; wvalid <= store; bready <= store;
                arvalid <= !store; rready <= !store;
            end
            if (awvalid && awready) awvalid <= 0;
            if (wvalid && wready) wvalid <= 0;
            if (arvalid && arready) arvalid <= 0;
            if ((bvalid && bready) || (rvalid && rready)) begin
                active <= 0; done <= 1;
                fault <= bready ? |bresp : |rresp;
                result <= bready ? 0 : rdata;
                bready <= 0; rready <= 0;
            end
        end
    end
endmodule
