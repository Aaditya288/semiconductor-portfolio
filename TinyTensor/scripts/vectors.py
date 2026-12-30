"""Independent integer model. File fields use row-major, least-significant lane first."""
import random
from pathlib import Path

def multiply(a, b):
    return [sum(a[4*i+k]*b[4*k+j] for k in range(4))
            for i in range(4) for j in range(4)]

def pack(values, bits):
    return ''.join(f'{x % (1 << bits):0{bits//4}x}' for x in reversed(values))

def cases():
    ident = [int(i == j) for i in range(4) for j in range(4)]
    mix = [-128,127,0,-1,2,-3,4,5,6,7,-8,9,10,-11,12,13]
    yield 'zero', [0]*16, mix
    yield 'left_identity', ident, mix
    yield 'right_identity', mix, ident
    yield 'max_sum', [-128]*16, [-128]*16
    yield 'min_sum', [-128]*16, [127]*16
    yield 'cancel', [127,-127,127,-127]*4, [-128]*16
    yield 'mixed', mix, mix[::-1]
    rng = random.Random(130)
    for i in range(256):
        yield f'random_{i}', [rng.randrange(-128,128) for _ in range(16)], [
            rng.randrange(-128,128) for _ in range(16)]

if __name__ == '__main__':
    with Path('results/vectors.txt').open('w') as f:
        for name, a, b in cases():
            c = multiply(a, b)
            assert all(-65024 <= x <= 65536 for x in c)
            print(pack(a,8), pack(b,8), pack(c,32), name, file=f)
