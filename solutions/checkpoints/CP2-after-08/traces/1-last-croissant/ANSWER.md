<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
<!-- lint-allow: number reason=the task number in the title, not a count -->
# CP2 trace 1 · Answer

**1. Two steps.** A `pc` names the label a process will run next, so the action that fired on a step is the label in the changed `pc` entry of the state the step starts from. From state 4 to state 5, `pc[b1]` moves from "Sell" to "Unlock": `b1` ran `Sell`, and since `saw[b1]` was 1, it sold, so `stock` drops to 0 and `sold` rises to 1. From state 7 to state 8, `pc[b2]` moves from "Sell" to "Unlock": `b2` ran `Sell`, and `sold` goes from 1 to 2 with `Stock = 1`. That is the step that breaks `NeverOversold`. When TLC finds a state that breaks an invariant, it prints a trace that ends in that state, so the breaking step is the last one in the table; who took it, and why, is what you have to read. <!-- lint-allow: number reason=state numbers and values of the trace in TASK.md, which matches generated/out for LastCroissant -->

**2. Where the value came from.** `Sell` tests `saw[b2] > 0`, not the case itself. `saw[b2]` became 1 on the step from state 3 to state 4, when `b2` ran `Look`. At that moment `b1` was already holding the lock, with `pc[b1] = "Sell"`: it had taken the lock and was about to sell the croissant. The lock did not stop `b2` from looking, because `Look` does not ask for it. Then `b1` sold and unlocked, and `b2` took the lock and acted on a glance that was one sale out of date. <!-- lint-allow: number reason=state numbers of the trace in TASK.md, which matches generated/out for LastCroissant -->

In other shortest traces `b2` looks before `b1` even takes the lock. What every violating run shares is that the barista who oversells looked before the other one sold. `MCLastCroissant.cfg` checks that over every behavior of the model with the same constants: each step that breaks the rule is a `Sell` by a barista whose `saw` no longer matches `stock`.

**3. Why the lock does not help, and the fix.** A lock keeps other lock-takers out between `Lock` and `Unlock`; it does nothing about steps that do not take it, such as `Look`. The bug is a check-then-act where the check is outside: the decision to sell is made on `Look`, before the lock, and the lock only protects the act. Move the `Look` statement, label and all, below `Lock`, so the glance happens while the barista holds the lock:

```text
  Lock:   await ~locked;
          locked := TRUE;
  Look:   saw := stock;
  Sell:   if saw > 0 then
            stock := stock - 1;
            sold := sold + 1;
          end if;
  Unlock: locked := FALSE;
```

`LastCroissantFixed.cfg` checks this version with `Baristas = {b1, b2}` and `Stock = 1`: TLC finds no violation of `NeverOversold`, every action fires, and the witness in which both baristas finish with the case empty is reached. Deleting the `Lock` label, rather than moving anything, also works: `await ~locked` and `locked := TRUE` then join `Look`'s step, so the glance happens in the same step that takes the lock. It is not what the question asked, but it is the same fix, so mark it right. `LastCroissantJoined.cfg` checks that version, with the same constants and the same result. (Deleting `Look` instead does not even translate: the first statement of a process body must carry a label.) Moving the `if` up into `Look`'s step removes the race in another way, because a glance and its sale become one atomic step that nobody can cut into. But then the lock protects nothing, and you have changed what the till does. Chapter 07 had a name for this: labels are atomicity. Where the label boundary falls is where another process can cut in.

If you said "the lock is broken": it is not. It is correct and too small. In real code this bug looks the same: a lock around the write, and not around the read that decided to write.
