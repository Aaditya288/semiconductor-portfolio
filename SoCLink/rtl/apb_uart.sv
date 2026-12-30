// 8N1. Each frame takes its own snapshot of the divisor.
module apb_uart(
    input wire clk, resetn, sel, penable, pwrite,
    input wire [11:0] off,
    input wire [31:0] pwdata, lanes,
    output reg [31:0] data,
    output reg err,
    input wire rx,
    output wire tx
);
    reg [15:0] divisor, tdiv, rdiv, tc, rc;
    reg [9:0] frame;
    reg [3:0] remaining, phase;
    reg meta, sample;
    reg [7:0] shift, received;
    reg valid, framing, overrun;
    wire busy = remaining != 0;
    assign tx = frame[0];
    wire [15:0] merged = (divisor & ~lanes[15:0]) | (pwdata[15:0] & lanes[15:0]);
    wire fire = sel && penable && !err;
    wire pop = fire && !pwrite && off==4;
    always @* begin
        data = 0; err = 0;
        case (off)
            0: err = !pwrite || (busy && lanes[0]);
            4: begin data = {24'b0,received}; err = pwrite || !valid; end
            8: data = {28'b0,overrun,framing,valid,busy};
            12: begin data = {16'b0,divisor}; err = pwrite && merged < 4; end
            default: err = 1;
        endcase
    end
    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            divisor <= 16; tdiv <= 0; tc <= 0;
            frame <= 10'h3ff; remaining <= 0;
        end else begin
            if (fire && pwrite && off==12) divisor <= merged;
            if (fire && pwrite && off==0 && lanes[0]) begin
                frame <= {1'b1,pwdata[7:0],1'b0};
                remaining <= 10; tdiv <= divisor; tc <= divisor-1'b1;
            end else if (busy) begin
                if (tc==0) begin
                    frame <= {1'b1,frame[9:1]};
                    remaining <= remaining-1'b1;
                    tc <= tdiv-1'b1;
                end else tc <= tc-1'b1;
            end
        end
    end
    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            meta <= 1; sample <= 1; phase <= 0; rdiv <= 0; rc <= 0;
            valid <= 0; framing <= 0; overrun <= 0;
            shift <= 0; received <= 0;
        end else begin
            meta <= rx; sample <= meta;
            if (pop) valid <= 0;
            if (fire && pwrite && off==8 && lanes[0]) begin
                if (pwdata[2]) framing <= 0;
                if (pwdata[3]) overrun <= 0;
            end
            if (phase==0) begin
                if (!sample) begin
                    phase <= 1; rc <= (divisor>>1)-1'b1; rdiv <= divisor;
                end
            end else if (rc!=0) rc <= rc-1'b1;
            else begin
                rc <= rdiv-1'b1;
                case (phase)
                    1: phase <= sample ? 0 : 2;
                    10: begin
                        phase <= 0;
                        if (!sample) framing <= 1;
                        else if (valid && !pop) overrun <= 1;
                        else begin received <= shift; valid <= 1; end
                    end
                    default: begin
                        shift <= {sample,shift[7:1]};
                        phase <= phase+1'b1;
                    end
                endcase
            end
        end
    end
endmodule
