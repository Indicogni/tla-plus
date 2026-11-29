<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP1 trace · Two tills, one shelf: answer

**1. The state and the step.** <!-- lint-allow: number reason=state indices into the golden trace in TASK.md --> State 7 is the first in which `NeverOversold` is false: `sold` is 3 with `Stock = 2`. The step into it, from state 6, is `Sell2`: `pc2` goes from "selling" to "idle", and only `Sell2` does that. TLC stops at the first state that breaks an invariant it was asked about, so for an invariant the bad state is always the last one in the trace. Which action took the step into it is the part you have to read.

**2. Where the value came from.** <!-- lint-allow: number reason=state indices into the golden trace in TASK.md --> `Sell2` writes `stock' = seen2 - 1`, and `seen2` is 2. Till 2 looked the count up on the step from state 2 to state 3 (`Look2`), when the shelf really did hold 2. Till 1 then sold twice, on the steps into states 4 and 6, and till 2 never looked again. So the last step writes 2 − 1 = 1 over a count of 0: the stock goes up and till 1's sales are partly undone. It is the race from chapter 00 with tills in place of transfers. The bug needs a look-up, then the other till's write, then the stale write.

**3. `StockAddsUp`.** <!-- lint-allow: number reason=state indices into the golden trace in TASK.md --> It is first false in state 7: 1 + 3 is not 2. Every earlier state satisfies both rules. In state 3, where the doomed look-up has already happened, `stock + sold` is 2 + 0 and nothing is wrong yet. A stale copy is not a violation. It becomes one only when it is written back. That is also why a test that inspects the state after each step sees nothing until the last one.

The two rules break together here. In other behaviors they do not: the count can already be wrong while `sold` is still within `Stock`, and `MCTwoTills.cfg` reaches such a state. A cfg that checks only one rule tells you only when that rule broke. `StockAddsUp` belongs in the cfg too.

**Why the answer is not an accident of this trace.** TLC breaks ties between equally short traces in its own way, so the state numbers above describe this trace only. The reasoning does not depend on them. `MCTwoTills.cfg` in this folder checks, over every behavior, that every step that makes `StockAddsUp` false is a `Sell` by a till whose kept count no longer matches `stock`. A look-up alone never breaks either rule.

**Why the cfg turns deadlock checking off.** With it on, TLC stops at the sold-out shop, a dead end it reaches before the oversell (`MCTwoTills.deadlock.cfg`), and `MCTwoTills.cfg` checks that the sold-out shop is the only dead end there is.

Marking: question 1 is right if you named state 7 and `Sell2`; question 2 if you traced the value to till 2's `Look2`. Both count toward the "both traces" line of the checkpoint README.
