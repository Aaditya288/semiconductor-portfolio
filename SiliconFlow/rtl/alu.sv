module alu(
 input wire clk, rst, in_valid,
 input wire [3:0] op,
 input wire [31:0] a,b,
 output reg out_valid, zero, carry, overflow,
 output reg [31:0] result
);
 reg [31:0] x,y;
 reg [3:0] code;
 reg active;
 always @(posedge clk) begin
   x <= a; y <= b; code <= op;
   active <= !rst && in_valid;
 end

 reg [31:0] r;
 reg c,v;
 wire signed [63:0] product = $signed(x)*$signed(y);
 always @* begin
   c=0; v=0;
   case(code)
    0: begin
      {c,r}={1'b0,x}+{1'b0,y};
      v=(x[31]==y[31]) && (r[31]!=x[31]);
    end
    1: begin
      r=x-y; c=(x>=y);
      v=(x[31]!=y[31]) && (r[31]!=x[31]);
    end
    2: r={31'b0,$signed(x)<$signed(y)};
    3: r={31'b0,x<y};
    4: r=x&y;
    5: r=x|y;
    6: r=x^y;
    7: r=x<<y[4:0];
    8: r=x>>y[4:0];
    9: r=$signed(x)>>>y[4:0];
    10: r=product[31:0];
    default: r=0;
   endcase
 end

`ifdef SPLIT
 // The low word is independent of operand signedness modulo 2^32.
 reg [31:0] low, other;
 reg [15:0] high;
 reg mul_q, valid_q, c_q, v_q;
 always @(posedge clk) begin
   low <= x*y[15:0];
   high <= x[15:0]*y[31:16];
   mul_q <= (code==10);
   other <= (code==10) ? 0 : r;
   valid_q <= !rst && active;
   c_q <= c; v_q <= v;
 end
 wire [31:0] value = mul_q ? low+{high,16'b0} : other;
 wire en = valid_q, cout=c_q, ov=v_q;
`else
 wire [31:0] value=r;
 wire en=active, cout=c, ov=v;
`endif
 always @(posedge clk) begin
   out_valid <= !rst && en;
   result <= (!rst && en) ? value : 0;
   zero <= !rst && en && (value==0);
   carry <= !rst && en && cout;
   overflow <= !rst && en && ov;
 end
endmodule
