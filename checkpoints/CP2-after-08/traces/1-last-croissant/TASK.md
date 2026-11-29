<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP2 trace · The last croissant

**Time:** about 15 minutes. Answer on paper first; run TLC only to check.

`LastCroissant.tla` models two baristas selling from one display case, in PlusCal. Someone sold the last croissant twice last week, so the till software now has a lock around the sale. Each barista glances at the case (`Look`), takes the lock (`Lock`), sells if the case looked non-empty (`Sell`), and releases the lock (`Unlock`). The case opens with `Stock = 1`.

The owner's rule is defined in the module:

```tla
NeverOversold == sold <= Stock
```

`LastCroissant.cfg` checks it, and TLC reports it violated, with this trace. The action names are left out on purpose. Remember what a `pc` value means in a translated algorithm: it names the label the process will run next.

| State | `pc[b1]` | `pc[b2]` | `saw[b1]` | `saw[b2]` | `stock` | `sold` | `locked` |
|---|---|---|---|---|---|---|---|
| 1 | `"Look"` | `"Look"` | `0` | `0` | `1` | `0` | `FALSE` |
| 2 | `"Lock"` | `"Look"` | `1` | `0` | `1` | `0` | `FALSE` |
| 3 | `"Sell"` | `"Look"` | `1` | `0` | `1` | `0` | `TRUE` |
| 4 | `"Sell"` | `"Lock"` | `1` | `1` | `1` | `0` | `TRUE` |
| 5 | `"Unlock"` | `"Lock"` | `1` | `1` | `0` | `1` | `TRUE` |
| 6 | `"Done"` | `"Lock"` | `1` | `1` | `0` | `1` | `FALSE` |
| 7 | `"Done"` | `"Sell"` | `1` | `1` | `0` | `1` | `TRUE` |
| 8 | `"Done"` | `"Unlock"` | `1` | `1` | `-1` | `2` | `TRUE` |

Read `LastCroissant.tla`, then answer:

1. Which barista took the step from state 4 to state 5, and which label did it run? Answer the same for the step from state 7 to state 8. <!-- lint-allow: number reason=state numbers of the trace above, which matches generated/out for LastCroissant -->
2. On the step that breaks `NeverOversold`, a barista sells from a case that is already empty. Which step produced the value that barista acted on, and where was the other barista in its own code at that moment?
3. The lock is held on every step that changes `stock`, so why does it not help? Move one labelled statement, and change nothing else, so that the lock does its job. Write the new process body.

Then check your answers against the trace `./tla` prints, which names each action but not the barista who took it: read that from the `pc` entry that changed.

```sh
./tla check checkpoints/CP2-after-08/traces/1-last-croissant
```

The answer is in `solutions/checkpoints/CP2-after-08/traces/1-last-croissant/ANSWER.md`.
