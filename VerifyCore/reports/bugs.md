# Mutation audit

Variant | Root cause | First case | Detector | Result | Log
---|---|---|---|---|---
count|Loads one extra word|single|COUNT|Detected|[log](../results/count.log)
stride|Skips every second destination word|multi|ADDRESS|Detected|[log](../results/stride.log)
irq|Drops enabled completion pulse|single|IRQ|Detected|[log](../results/irq.log)
reset|Ignores reset while writing|abort_write|FSM|Detected|[log](../results/reset.log)
bitflip|Flips the low bit in the staging register|single|DATA|Detected|[log](../results/bitflip.log)
stall|Moves address before acceptance|slow_write|STABILITY|Detected|[log](../results/stall.log)
early|Stops with one word outstanding on multiword copies|multi|FSM|Detected|[log](../results/early.log)
