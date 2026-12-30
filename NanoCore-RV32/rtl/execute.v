module alu(input [4:0] op, input [31:0] a,b, output reg [31:0] y);
    `include "ops.vh"
    always @* begin
        case (op)
            SUB: y=a-b;
            AND_: y=a&b;
            OR_: y=a|b;
            XOR_: y=a^b;
            SLL: y=a<<b[4:0];
            SRL: y=a>>b[4:0];
            SLT: y={31'b0,$signed(a)<$signed(b)};
            default: y=a+b;
        endcase
    end
endmodule

module branch_unit(input [4:0] op, input [31:0] pc,a,b,imm,
                   output taken, output [31:0] target);
    `include "ops.vh"
    assign taken = op==JAL || op==JALR ||
                   (op==BEQ && a==b) || (op==BNE && a!=b);
    assign target = op==JALR ? ((a+imm)&32'hfffffffe) : pc+imm;
endmodule

module execute(input [4:0] op, input [31:0] pc,a,b,imm,
               output [31:0] result, successor, output taken, fault);
    `include "ops.vh"
    wire [31:0] y,target;
    alu arithmetic(op,a,op<=SLT ? b : imm,y);
    branch_unit flow(op,pc,a,b,imm,taken,target);
    assign result = op==LUI ? imm : (op==JAL || op==JALR) ? pc+4 : y;
    assign successor = taken ? target : pc+4;
    // Both memory windows are 1 KiB. Out-of-window fetch faults at fetch PC.
    assign fault = op==BAD || |pc[31:10] || |pc[1:0] ||
                   (taken && |target[1:0]) ||
                   ((op==LW || op==SW) && (|y[31:10] || |y[1:0]));
endmodule
