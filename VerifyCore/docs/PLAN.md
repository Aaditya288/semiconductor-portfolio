# Verification plan • baseline 1

Freeze the following contract before testbench development. At every rising edge a synchronous active-high reset cancels pending work and clears all registers. Combinational request and IRQ suppression applies immediately during reset. Accepted memory writes persist. One 32-bit CSR write per edge when idle, combinational readback. Word indices 0 SRC, 1 DST, 2 LEN in words, 3 CFG (bit 0 interrupt enable, other bits must be zero), 4 CTRL (write bit 0 start, reads zero), 5 STATUS (bits 0 busy, 1 done, 2 error), others read zero. Ignore all busy writes including starts and writes on the final beat. Done/error sticky until reset or next accepted start. Pulse IRQ for one cycle on enabled success only.

Reject length outside 1..64, unaligned byte addresses, any byte outside 0..4095 including wrapped ranges, reserved configuration or intersecting intervals including identical bases. Set error without traffic. Adjacent intervals legal. No partial invalid copies. Valid start enters READ, accepted read captures data and enters WRITE, accepted write advances both pointers by four and decrements remaining words. Last write returns to IDLE. Hold valid, direction, address and write payload through stalls. Shared port accepts exactly when valid and ready at rising edge with same-edge read data.

|ID|Obligation|Directed scenarios / additional stimulus|Oracle|
|---|---|---|---|
|R1|Reset and abort|idle_reset, abort_read, abort_write, recovery|zero registers, no traffic, committed prefix retained|
|R2|Copy, count, address|single, multi, maximum, adjacent, random_*|exact bus order, data and final RAM|
|R3|Flow control|slow_read, slow_write, random_*|stable stalls, no duplicated beats|
|R4|Validate length and mode|zero, long, reserved|error only|
|R5|Validate ranges|bad_src, bad_dst, wrap_src, wrap_dst, edge, cross_end|no invalid requests|
|R6|Alignment|mis_src, mis_dst, mis_both|error only|
|R7|Overlap|same, forward, reverse, adjacent|intersection rejected|
|R8|IRQ and status|single, multi, recovery, restart|one pulse if enabled, sticky flag|
|R9|CSR isolation|busy_writes, restart|readback and unchanged operation|

Goal: hit every declared Python bin including size × IRQ and direction × stall, detect all seven isolated mutants, pass every clean vector with zero assertion failures and bounded simulation time. Check reset in all states. Each named case counts once, including composite cases. Separate UVM smoke and formal gates. Any mismatch, missing vector, timeout, or tool failure fails its gate. Formal safety scope excludes eventual progress. Coverage closure does not imply exhaustive verification.
