# Bounded safety audit

Run make formal with Yosys 0.52. The built-in SAT solver operates on a single synchronous clock with one transition per step. The only environment assumption is reset at the initial sample. Initial DUT registers are arbitrary. The past_valid flag gates history. All later reset, CSR, ready and read-data inputs are unconstrained. There is no fair-ready assumption or RAM coherence constraint.

checks.svh contains clocked immediate assertions using history. async2sync and chformal lower edge checks to SAT-compatible circuitry. The 12-step query covers the encoded sampling window including initialization and any history latency. The check includes legal transitions, reset, remaining count, write provenance and range, stall stability, increments, completion and interrupt. See reports/formal.log. The independent reach.ys removes assertions and asks for a ready write at step 10 followed by IRQ at 11. See reports/reach.log for the witness.

This is bounded model checking. A 64-word copy takes at least 128 service edges. This depth cannot cover that complete trace. The checks neither prove arbitrary-length safety nor establish liveness, external memory behavior, full data equivalence or timing closure. No SymbiYosys wrapper or external SMT solver was used for these SAT queries.
