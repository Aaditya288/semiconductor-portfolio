"""Tiny assembler. Registers are integers, branch and jump offsets are bytes."""
from pathlib import Path
from random import Random

FUN = dict(add=0, sub=0x100, sll=1, slt=2, xor=4, srl=5, **{'or':6,'and':7})

def encode(name, d, a=0, b=0):
    if name == 'raw':
        return d
    if name == 'lui':
        return (a << 12) | d << 7 | 55
    if name == 'jal':
        j = a & 0x1fffff
        return (j>>20)<<31 | (j&1023*2)<<20 | (j&2048)<<9 | (j&0xff000) | d<<7 | 111
    if name in FUN:
        f = FUN[name]
        return (f>>3)<<25 | b<<20 | a<<15 | (f&7)<<12 | d<<7 | 51
    if name in ('beq','bne'):
        # d and a are the two source indices.
        return ((b&4096)<<19 | (b&2016)<<20 | a<<20 | d<<15 |
                (name=='bne')<<12 | (b&30)<<7 | (b&2048)>>4 | 99)
    if name == 'sw':
        return (b&4064)<<20 | d<<20 | a<<15 | 0x2000 | (b&31)<<7 | 35
    return (b&4095)<<20 | a<<15 | d<<7 | dict(addi=19,lw=0x2003,jalr=103)[name]

def cases():
    # A final self-jump is a test boundary. It is a real retired instruction.
    yield 'fibonacci', [
        ('addi',1,0,0), ('addi',2,0,1), ('addi',3,0,10),
        ('add',4,1,2), ('add',1,2,0), ('add',2,4,0),
        ('addi',3,3,-1), ('bne',3,0,-16), ('sw',1,0,0)], 55
    arr = [7,-3,12,0,9,-4]
    yield 'sum', [i for k,v in enumerate(arr) for i in
                  [('addi',1,0,v),('sw',1,0,4*k)]] + [
        ('addi',2,0,0), ('addi',3,0,24), ('addi',4,0,0),
        ('lw',5,2,0), ('add',4,4,5), ('addi',2,2,4),
        ('bne',2,3,-12), ('sw',4,0,0)], sum(arr)
    yield 'edges', [
        ('addi',0,0,99), ('lui',1,0x80000), ('addi',2,1,-1),
        ('addi',3,2,1), ('sub',4,0,1), ('slt',5,1,2),
        ('addi',6,0,-1), ('srl',7,1,6), ('sll',8,5,6),
        ('and',9,1,2), ('or',10,1,2), ('xor',11,1,2),
        ('addi',12,0,1024), ('sw',3,12,-4), ('lw',0,12,-4),
        ('lw',13,12,-4), ('sw',13,0,0)], 0x80000000
    yield 'flow', [
        ('beq',0,0,12), ('sw',1,0,0), ('raw',0),
        ('jal',1,12), ('addi',2,0,42), ('jal',0,16),
        ('addi',1,1,1), ('jalr',3,1,0), ('sw',0,0,0),
        ('beq',2,0,8), ('bne',2,2,8), ('sw',2,0,0)], 42
    yield 'bypass', [
        ('addi',1,0,9), ('addi',1,1,2), ('add',1,1,1), ('sw',1,0,4),
        ('lw',2,0,4), ('beq',2,1,8), ('raw',0),
        ('addi',3,0,45), ('sw',3,0,8), ('lw',4,0,8),
        ('jalr',5,4,4), ('raw',0), ('sw',5,0,0)], 44
    for n,word in [('illegal',0xffffffff),('sra',0x40005033),('halfjump',encode('jal',2,2)),
                   ('store_align',encode('sw',1,0,2)),('load_align',encode('lw',1,0,1)),
                   ('store_range',encode('sw',1,0,1024)),('load_range',encode('lw',2,0,-4)),
                   ('fetch_range',encode('jal',1,1024))]:
        yield n, [('addi',1,0,7),('sw',1,0,0),('raw',word),('sw',0,0,0)], None
    for seed in range(10):
        rng = Random(seed)
        code = [('sw',0,0,k*4) for k in range(8)]
        for _ in range(218):
            op = rng.choice(list(FUN)+['addi']*4+['sw','lw','lui','beq','bne','jal'])
            d,a,b = [rng.randrange(32) for _ in range(3)]
            if op in ('lw','sw'):
                a,b = 0,4*(b%8)
            elif op=='addi':
                b = rng.randrange(-2048,2048)
            elif op=='lui':
                a = rng.randrange(1<<20)
            elif op in ('beq','bne'):
                b = 8
            elif op=='jal':
                a = 8
            code.append((op,d,a,b))
        yield f'random{seed}',code+[('add',0,0,0)],'random'

def assemble(name,code):
    rows = code + [('jal',0,0)]
    words = [encode(*row) for row in rows]
    assert len(words)<=256
    base = Path('programs')/name
    base.with_suffix('.hex').write_text(''.join(f'{w:08x}\n' for w in words+[0]*(256-len(words))))
    base.with_suffix('.lst').write_text(''.join(
        f'{4*k:04x}  {w:08x}  {row[0]:6} '+', '.join(map(str,row[1:]))+'\n'
        for k,(w,row) in enumerate(zip(words,rows))))
    return words
