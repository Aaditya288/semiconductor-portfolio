# Interview rehearsal

Use first-person language only for steps you can reproduce and explain. If asked about assistance, explain what was generated and show what you independently reran, modified and debugged.

## 30 seconds

SiliconFlow is a 32-bit pipelined ALU targeting SKY130 high-density cells. I compared a one-cycle baseline with a two-cycle split multiplier. Both went through the same seeded regression at RTL and again after cell mapping. What interested me most was the gap between timing and physical correctness. A timing report can show margin while the router still reports shorts. I kept those results separate.

## Two minutes

The interface accepts two operands, a four-bit operation and a valid bit on each rising edge. The baseline samples its inputs and registers the answer one edge later. A reset invalidates the transaction in flight. There is no backpressure. I tested arithmetic with cases that separate unsigned carry from signed overflow, and compared arithmetic right shift with floor division on negative integers.

A Python oracle writes the answer expected on every edge. SystemVerilog reads a vector, drives it before the clock, and checks all 36 output bits after the nonblocking updates. There are 4096 boundary combinations and 10000 seeded stimulus clocks per architecture, plus initialization and draining. I repeated this with the actual SKY130 functional models.

I used Yosys for generic logic and ABC for mapping, then OpenROAD for physical implementation. The baseline contains 3694 mapped cells including 105 flip-flops. The alternative registers parts of the product, increasing the mapped register count to 189. The low half identity works because the entire operation is modulo two to the thirty-second power.

For timing, I constrained synchronous reset like data, checked both maximum and minimum paths and compared ideal and propagated clock results. At 20 ns the baseline had only about 15 ps of estimated hold margin after CTS. That is why I would never defend the implementation using setup slack alone. I would open VERIFICATION_STATUS.md and the raw physical reports before discussing which checks succeeded.

## Five-minute walkthrough

**Minute 1 · Interface.** Draw the architecture and write three edge numbers. At edge 0 sample 7 and 5 with ADD, at edge 1 accept a bubble and present 12, at edge 2 present an invalid slot. Repeat with reset asserted on edge 1. The 12 must disappear. Explain how resetting valid while keeping input registers unreset reduces reset fanout. Show that output flags clear on invalid cycles. A consumer must use valid, since zero data can also be a real answer.

**Minute 2 · Arithmetic.** Sketch one extra bit above a 32-bit adder. FFFFFFFF plus one produces carry and zero. 7FFFFFFF plus one produces overflow and a negative sign. Compare the sign rule in RTL with the range test in Python. Then use −8 shifted right twice to explain why treating the left operand as unsigned creates a completely different result. Show the low five bits of B and demonstrate a shift request of 32.

**Minute 3 · The alternative.** Write B as two 16-bit halves. Use A=3 and B=65538 to get 196614. Only the bottom 16 bits of the high partial product can survive the shift. Explain why negative numbers obey the same low-word identity. Point at low, high, other and valid_q in rtl/alu.sv. Every nonmultiply result must also wait one more cycle. Explain why an extra register can improve a critical path yet increase clock capacitance. Compare mapped cell counts and latency.

**Minute 4 · Evidence.** Open the testbench and one memory row. Explain strict inequality with X states and the one-nanosecond sampling offset. Show a passing simulation line, then show the mapped netlist instantiating a dfxtp cell. Point out the separate generic equivalence check. In the synthesis report find the two ABC warnings. Show the top-level clock and the constraints on reset. Describe one scenario the testbench does not cover, such as an asynchronous input transition near the active edge.

**Minute 5 · Physical decisions.** Trace a placed flip-flop through cts.def. Find the net named clk, its root buffer, a leaf branch and a sink. In flow.log point to the 105 sinks and compare pre-CTS and post-CTS hold slack. Explain that global guides can fit even when local pin access is difficult. Read the actual router and independent rule-deck results. Describe the next experiment you would run, keeping the netlist and timing constraints fixed, changing one routing choice and measuring the same classes of violations. Finish with the single-corner limitation.

## Resume wording after independent reproduction

- Verified two 32-bit pipelined ALU architectures over 14,100 cycles each at RTL and again using SKY130 mapped functional cell models.
- Compared 105 versus 189 mapped flip-flops and analyzed placement and clock-tree effects on setup and hold slack with OpenROAD at TT, 1.8 V, 25 °C.

## Follow-up drills

- If the interviewer asks for your biggest mistake, describe the actual tool incompatibility, the error message and how the direct flow isolated it.
- If asked which architecture wins, first identify the client's latency budget. Compare equivalent interfaces before citing a faster path.
- If asked about coverage, show the boundary enumeration and random distributions. No functional coverage percentage was collected.
- If asked for maximum speed, describe a constrained sweep and the need to re-evaluate hold, electrical rules and multiple PVT corners.

## 75 technical questions with answers

1. **What is CMOS?** Complementary pull-up and pull-down transistor networks implement logic. A stable ideal inverter has no direct supply path.

2. **What is a standard cell?** A characterized layout block such as a NAND or flip-flop with fixed height, legal pin positions and timing models.

3. **Why size a gate up?** Extra drive lowers delay into a heavy load but raises input capacitance and area.

4. **What does HD stand for?** High density. This project uses the sky130_fd_sc_hd library.

5. **What is a PDK?** The process design kit supplies technology data and rules so tools can interpret a specific fabrication process.

6. **How do Liberty and LEF differ?** Liberty describes electrical behavior. LEF exposes dimensions, pins and obstructions for physical implementation.

7. **What is RTL?** It describes data transformations between registers on specified clock events.

8. **Why use nonblocking assignments?** All registers sample their old inputs together and publish updates later in the simulation time step.

9. **Why assign defaults in the case block?** Defaults cover every path, preventing old values from requiring level-sensitive storage.

10. **What exactly is latency here?** Count edge intervals from acceptance to output. Two banks in the baseline give one interval.

11. **What is throughput?** After filling, one valid result can leave per rising edge if requests arrive continuously.

12. **Why leave input data unreset?** Validity prevents stale data from reaching the interface. This reduces reset load but allows internal switching.

13. **How is a bubble different from reset?** A bubble inserts one invalid slot. Reset also discards outstanding slots.

14. **How do you detect signed add overflow?** Equal operand signs and a different result sign mean the signed range was exceeded.

15. **Does carry imply overflow?** FFFFFFFF plus one wraps unsigned but represents −1 plus one exactly.

16. **What does subtraction carry mean?** It is one if unsigned A is at least B, equivalent to no borrow.

17. **Why cast before arithmetic shift?** An unsigned left operand can make the vacated positions fill with zeros.

18. **How do you test signed comparison?** Use FFFFFFFF and 1. Signed less-than is true and unsigned less-than is false.

19. **Why discard upper product bits?** The interface is 32 bits. A full product would change the specification and hardware cost.

20. **Why are 16 bits sufficient for the high partial term?** After the 16-bit shift its upper half lies outside the returned word.

21. **What does synthesis elaborate?** It resolves module hierarchy, constants, parameters and generate choices into hardware operations.

22. **What does process conversion do?** Procedural assignments become multiplexers and storage elements.

23. **Why can generic gate counts mislead?** A generic Boolean node may map to several cells or combine with neighbours in one complex cell.

24. **How did you map registers?** Yosys dfflibmap matched storage to library flip-flops. ABC mapped the combinational network.

25. **How did you check for latches?** Read the proc diagnostics and run the selection assertion on inferred latch cells before mapping.

26. **Why exclude cells?** The PDK lists cells to avoid during synthesis, including physical-only or problematic choices.

27. **What is a critical path?** The path with least timing slack for a specified check and corner.

28. **What is setup time?** Data must be stable for a specified interval before the capture edge.

29. **What is hold time?** Data must remain stable long enough after the capture edge.

30. **How is setup slack computed?** Required arrival minus latest actual arrival. Positive values indicate margin.

31. **How is hold slack computed?** Earliest arrival minus minimum required arrival. A negative value means the transition came too early.

32. **Can a slower clock cure hold?** Same-edge hold generally remains unchanged because both edges move together.

33. **How can you repair hold?** Delay the fast data branch with buffers and recheck setup and other fanouts.

34. **How can you repair setup?** Reduce logic depth or loading, improve placement or pipeline with valid alignment.

35. **What is clock skew?** The difference between clock arrival times at two sinks.

36. **Does positive capture skew help?** A later capture clock gives setup extra time and tightens the same-edge hold requirement.

37. **What is clock insertion delay?** Latency from clock source to a particular sink along the physical network.

38. **Why add uncertainty?** It reserves margin for jitter and modelling error. The chosen allowances are interface assumptions.

39. **What is metastability?** A flip-flop sampling near a transition can take unusually long to resolve.

40. **How would you cross domains?** Use a synchronizer for a stable single-bit level and a handshake or asynchronous FIFO for coherent data.

41. **Why no false reset path?** Reset is synchronous and must meet input and register timing like ordinary data.

42. **What is WNS?** Worst negative slack describes the largest deficit. Report signed worst slack separately when there is positive margin.

43. **What is TNS?** Sum negative endpoint slacks for one check. One bad endpoint contributes once.

44. **What is a PVT corner?** A combination of process speed, supply voltage and temperature used to characterize cells.

45. **Why run multiple corners?** The slowest data path and the shortest hold path may occur under different conditions.

46. **What is floorplanning?** Choose a boundary, usable core, rows, pin locations and power distribution.

47. **Why leave white space?** Placement repair, clock buffers and routing detours all consume resources.

48. **What is target utilization?** The requested ratio of cell area to usable core area. Row snapping and inserted cells change achieved density.

49. **What is a tap cell?** A connection between substrate or well and a supply to control body potential and reduce latch-up risk.

50. **What are endcaps?** Boundary cells terminate rows to satisfy library-specific edge rules when required.

51. **Why use a power grid?** Parallel paths distribute current and reduce voltage drop across the core.

52. **What is IR drop?** Resistance times current reduces voltage at the load. A connected grid can still suffer excessive drop.

53. **What is electromigration?** Sustained current density can move metal atoms and damage a conductor over time.

54. **What is global placement?** It optimizes approximate cell positions against density, connectivity and timing objectives.

55. **What is legalization?** It aligns cells to permitted sites and rows without overlap.

56. **What is HPWL?** Sum the width and height of the bounding box for each net to estimate wire cost.

57. **What is congestion?** Local routing demand approaches or exceeds available tracks. Global averages can conceal hot spots.

58. **What does CTS build?** A buffered distribution tree to control clock load, slew, latency and skew.

59. **Why recheck hold after CTS?** Real launch and capture insertion delays replace the ideal clock assumption.

60. **How does detailed routing differ from global routing?** Global routing allocates corridors. Detailed routing assigns tracks, wire shapes and vias.

61. **What is a via?** A conductive connection between adjacent routing layers with size and enclosure rules.

62. **What is the antenna effect?** Charge collected on partly built wiring can damage a connected gate during plasma processing.

63. **How can antenna errors be fixed?** Change the fabrication-stage exposed length using a jumper or add an allowed discharge diode and recheck.

64. **What does SPEF contain?** A network of extracted interconnect resistances and capacitances for annotated timing.

65. **Why does parasitic capacitance matter?** The driver must supply charge. Extra capacitance increases switching energy and can slow a transition.

66. **What is dynamic power?** Net switching scales approximately as activity times capacitance times voltage squared times frequency.

67. **What is internal power?** Energy consumed inside cells during transitions, including short-circuit current and internal nodes.

68. **What is leakage?** Static current through devices even without transitions. It depends on state and PVT.

69. **What does DRC verify?** Geometry against the enabled rule deck, for example metal spacing and via enclosure.

70. **Can a DRC-clean design fail LVS?** Yes. A missing connection can be geometrically legal yet electrically wrong.

71. **What does LVS compare?** Layout-extracted connectivity and devices against the intended schematic or netlist.

72. **What is GDSII?** A hierarchical stream of layout geometry and labels. Logical timing constraints live separately.

73. **How did you debug the flow?** I separated simulation, mapping, physical implementation and checking so a tool error could be localized by its last log entry.

74. **What would you check if only SPLIT fails?** Align the expected queue by two edges, check partial product widths and test a reset between accept and return.

75. **What limits the internship claim?** Quote the actual tool, corner and evidence. Fabricated silicon, production signoff and measured chip power are outside this experiment.

