# 50 interview questions with answers

Try answering out loud first. Give a concrete signal or number whenever possible.

## Data movement

1. **What does the CPU still do?** It programs two addresses, a length and a mode, then launches and handles completion.
2. **Why use DMA?** It frees the processor from issuing a load and store for every word. Setup can dominate tiny copies.
3. **Why advance by four?** Each 32-bit word occupies four consecutive byte addresses.
4. **How many address bits select a word here?** Ten. A 4096-byte RAM holds 1024 words, indexed by bits 11 through 2 after validation.
5. **Why validate high address bits?** Truncating to the RAM index alone would alias byte 4096 onto byte zero.
6. **What is the largest legal starting address for 64 words?** 4096 minus 256 equals 3840, provided the other interval is disjoint.
7. **Why is the counter seven bits wide?** Six unsigned bits stop at 63. The design must represent 64 and zero.
8. **What is a half-open interval?** It includes its base and excludes its end. A four-byte copy at zero touches [0,4).
9. **When do two ranges intersect?** Each base must be below the other range's exclusive end.
10. **What fails with a narrow endpoint?** Adding four to 0xfffffffc can wrap to zero. A 33-bit endpoint preserves the carry.

## RTL

11. **Why keep working pointers separate?** The programmed addresses remain readable and reusable across launches.
12. **Why hold one word?** The memory port cannot read and write simultaneously. The register also tolerates write stalls.
13. **What accepts a beat?** Valid and ready sampled high together on a rising edge.
14. **Can ready be high first?** Yes. Alone it causes no transfer.
15. **Can read data change during a stall?** Yes. Only the accepted read sample is consumed.
16. **Which signals stay stable on a denied write?** Valid, direction, address and payload until acceptance or reset.
17. **Why decrement after a write?** That edge commits a word to the destination.
18. **Why compare left to one?** Nonblocking updates commit later. The old count still includes the current word.
19. **What is throughput with no stalls?** One word every two service clocks, or two payload bytes per clock.
20. **What happens on a permanent stall?** Busy can remain asserted forever. Reset is the only abort mechanism.
21. **How does reset affect RAM?** Accepted writes remain. A pending request is suppressed and the controller clears at the edge.
22. **Can software start on the final write edge?** No. Busy is still high before that edge. Use the following idle edge.
23. **Can done and IRQ have different widths?** Yes. Done persists and enabled IRQ lasts one cycle.
24. **Can an invalid launch interrupt?** No. Software must inspect the error flag.
25. **Is this AXI?** No. The port combines request and acceptance and has no independent read-response channel.

## Verification

26. **How is the reference independent?** Python snapshots source words and derives addresses from the index instead of sampling DUT output.
27. **Why compare the full RAM?** It catches persistent corruption beyond the intended destination.
28. **Why also check every beat?** Duplicate writes of identical data can escape a final-state check.
29. **What is a transaction?** A structured description of an operation. Copy holds a command, while a packed SV vector holds one cycle.
30. **How do you replay a failure?** Restore the seed list and order, inspect the first failing case and use the VCD around its timestamp.
31. **Why constrain random inputs?** To spend most random cycles on legal copies. Directed commands cover rejection paths.
32. **What does the UVM sequencer do?** It hands sequence items to the driver and coordinates item completion.
33. **What is a virtual interface?** A class-accessible handle to the static signal interface instantiated in the top module.
34. **Why use the configuration database?** It supplies the bus handle without hardcoding the top hierarchy into classes.
35. **Why register classes with the factory?** Type-based creation supports substitution through overrides without editing callers.
36. **What does an objection do?** It keeps the run phase alive while the sequence is executing.
37. **What is an analysis port?** A broadcast path from the monitor to subscribers such as the scoreboard and coverage collector.
38. **Why allocate fresh observed objects?** Reusing a handle can change previously retained observations.
39. **What caused the initial UVM failure?** The monitor read old sticky done on the new start edge and ended the command immediately.
40. **What is the UVM scope gap?** Only legal transfers run there. Resets during traffic and invalid commands run in Icarus.

## Evidence and trade-offs

41. **What is a coverage cross?** Joint bins such as minimum length with IRQ disabled and minimum length with IRQ enabled.
42. **What does 42 of 42 mean?** Every listed functional category was hit. It says nothing about unlisted behaviors or line coverage.
43. **What is the difference between overlapping and nonoverlapping SVA implication?** For a one-cycle antecedent, |-> begins checking now and |=> begins on the next sample.
44. **Why use disable iff?** Reset can cancel an outstanding obligation. Separate reset assertions check the cancellation behavior.
45. **Why inject a defect?** To show a checker can reject a known bad behavior and localize its first symptom.
46. **Why demand the expected fatal tag?** A build failure or unrelated crash provides no evidence that a specific checker works.
47. **What can bounded SAT demonstrate?** No counterexample exists for the encoded properties and assumptions within the checked horizon when the query succeeds.
48. **Why ask for a witness?** It confirms at least one path can reach an accepted write and IRQ, reducing concern about unreachable behavior.
49. **What does the cell count tell you?** It describes the mapped generic logic under this synthesis flow. Physical area and timing require a target library and constraints.
50. **What would you add next?** A response channel with errors. Define whether a failed write counts, how status records partial progress and how the scoreboard handles retries before adding bursts.
