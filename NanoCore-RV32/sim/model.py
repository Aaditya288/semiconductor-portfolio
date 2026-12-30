"""Instruction-level oracle. No imports from the assembler or RTL."""
MASK = 0xffffffff

def signed(value, bits=32):
    sign = 1 << (bits-1)
    return (value ^ sign)-sign

def run(words):
    regs,mem,pc,trace = [0]*32,{},0,[]
    for _ in range(2000):
        if pc>=1024 or pc%4:
            break
        w = words[pc//4] if pc//4<len(words) else 0
        opcode,rd,f = w&127,(w>>7)&31,(w>>12)&7
        x,y = regs[(w>>15)&31],regs[(w>>20)&31]
        imm = signed(w>>20,12)
        nxt,val,store = pc+4,None,None
        if opcode==0x33:
            val = {(0,0):x+y,(32,0):x-y,(0,7):x&y,(0,6):x|y,
                   (0,4):x^y,(0,1):x<<(y%32),(0,5):x>>(y%32),
                   (0,2):int(signed(x)<signed(y))}.get((w>>25,f))
            if val is None:
                break
        elif opcode==19 and f==0:
            val = x+imm
        elif opcode==55:
            val = w & 0xfffff000
        elif opcode in (3,35) and f==2:
            offset = imm if opcode==3 else signed((w>>25)*32+rd,12)
            addr = (x+offset)&MASK
            if addr%4 or addr>=1024:
                break
            if opcode==3:
                val = mem[addr]
            else:
                store = (addr,y)
        elif opcode==99 and f in (0,1):
            delta = -(w>>31)*4096 + (rd&1)*2048 + ((w>>25)&63)*32 + (rd&30)
            if (x!=y)==bool(f):
                nxt = pc+delta
        elif opcode==111:
            delta = -(w>>31)*1048576 + (w&0xff000) + ((w>>20)&1)*2048 + ((w>>21)&1023)*2
            nxt,val = pc+delta,pc+4
        elif opcode==103 and f==0:
            nxt,val = (x+imm)&~1,pc+4
        else:
            break
        nxt &= MASK
        if nxt%4:
            break
        wr = int(val is not None and rd!=0)
        if wr:
            regs[rd] = val&MASK
        if store:
            mem[store[0]] = store[1]
        trace.append((pc,w,nxt,wr,regs[rd] if wr else 0,store))
        if pc==4*(len(words)-1) and w==111:
            return trace,regs,mem,None
        pc = nxt
    else:
        raise RuntimeError('Reference timeout')
    return trace,regs,mem,pc
