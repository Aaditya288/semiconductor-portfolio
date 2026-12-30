module decoder(input [31:0] insn, output reg [4:0] op);
    `include "ops.vh"
    wire [2:0] f3 = insn[14:12];
    always @* begin
        op = BAD;
        case (insn[6:0])
            7'h33: case ({insn[31:25], f3})
                10'h000: op=ADD;
                10'h100: op=SUB;
                10'h007: op=AND_;
                10'h006: op=OR_;
                10'h004: op=XOR_;
                10'h001: op=SLL;
                10'h005: op=SRL;
                10'h002: op=SLT;
                default: op=BAD;
            endcase
            7'h13: if (f3==0) op=ADDI;
            7'h03: if (f3==2) op=LW;
            7'h23: if (f3==2) op=SW;
            7'h63: if (f3==0) op=BEQ; else if (f3==1) op=BNE;
            7'h37: op=LUI;
            7'h6f: op=JAL;
            7'h67: if (f3==0) op=JALR;
            default: op=BAD;
        endcase
    end
endmodule

module immediate(input [31:0] i, output reg [31:0] imm);
    always @* begin
        case (i[6:0])
            7'h23: imm={{20{i[31]}},i[31:25],i[11:7]};
            7'h63: imm={{19{i[31]}},i[31],i[7],i[30:25],i[11:8],1'b0};
            7'h37: imm={i[31:12],12'b0};
            7'h6f: imm={{11{i[31]}},i[31],i[19:12],i[20],i[30:21],1'b0};
            default: imm={{20{i[31]}},i[31:20]};
        endcase
    end
endmodule

module control(input [4:0] op, output write_rd, load, store, use_a, use_b);
    `include "ops.vh"
    assign load = op==LW;
    assign store = op==SW;
    assign write_rd = op<=LW || op==LUI || op==JAL || op==JALR;
    assign use_a = op<=BNE || op==JALR;
    assign use_b = op<=SLT || store || op==BEQ || op==BNE;
endmodule
