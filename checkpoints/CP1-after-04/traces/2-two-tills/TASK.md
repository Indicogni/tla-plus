<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP1 trace · Two tills, one shelf

**Time:** about 15 minutes. Answer on paper first; run TLC only to check.

`TwoTills.tla` models two tills selling the same item from one shelf. A sale takes two steps: the till looks up the stock count and keeps it (`seen1` or `seen2`), then writes back the count it kept minus one and records the sale in `sold`. The shelf starts with `Stock = 2` items.

The owner has two rules, both defined in the module:

```tla
NeverOversold == sold <= Stock
```

```tla
StockAddsUp == stock + sold = Stock
```

`TwoTills.cfg` checks `TypeOK` and `NeverOversold`, not `StockAddsUp`. TLC reports it violated, with this trace. The action names are left out on purpose.

| State | `stock` | `sold` | `pc1` | `pc2` | `seen1` | `seen2` |
|---|---|---|---|---|---|---|
| 1 | `2` | `0` | `"idle"` | `"idle"` | `0` | `0` |
| 2 | `2` | `0` | `"selling"` | `"idle"` | `2` | `0` |
| 3 | `2` | `0` | `"selling"` | `"selling"` | `2` | `2` |
| 4 | `1` | `1` | `"idle"` | `"selling"` | `2` | `2` |
| 5 | `1` | `1` | `"selling"` | `"selling"` | `1` | `2` |
| 6 | `0` | `2` | `"idle"` | `"selling"` | `1` | `2` |
| 7 | `1` | `3` | `"idle"` | `"idle"` | `1` | `2` |

Read `TwoTills.tla`, then answer:

1. In which state is `NeverOversold` first false, and which action took the step into it?
2. On that same step the stock count goes up, though nobody delivered anything. Where did the value it wrote come from? Name the step that produced it.
3. `StockAddsUp` is not in the cfg. What is the first state of this trace in which it is false? Is any state before that one wrong by either rule?

Then check your answers against the trace `./tla` prints, which names each action:

```sh
./tla check checkpoints/CP1-after-04/traces/2-two-tills
```

The answer is in `solutions/checkpoints/CP1-after-04/traces/2-two-tills/ANSWER.md`.
