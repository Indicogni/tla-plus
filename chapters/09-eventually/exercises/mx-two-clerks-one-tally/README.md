---
id: 09-mx
tier: mixed
minutes: 20
lesson: 09-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 09-mx · Two clerks, one tally

**Tier:** mixed. **Time:** about 20 minutes. Off the core clock: this is on the mastery path.

Two clerks each record one sale on a shared tally. Recording takes two steps: read the tally onto a scratch note, then write the note plus one back. When both clerks are done, the shift is over. The requirement: by the end of the shift, the tally shows both sales.

`Tally.tla` declares a variable `lock` that nothing uses yet.

1. Run `./tla check 09-mx`. The safety cfg passes. The liveness cfg fails. Read how the trace ends, and what the tally says there. The trace shows only the variables that change; `./tla trace --full` shows every variable in every state.
2. Before you change anything, write down in one sentence what went wrong between the two clerks, in the order the trace shows.
3. Fill gaps g1 and g2 so that the two clerks cannot interleave the way the trace shows.
4. Run the check. Both cfgs must pass, with every action firing and the witness reached.

Then ask: this requirement was written as liveness. Could you have written it as an invariant instead, and what would TLC's trace have looked like?

Both cfgs must meet the same goal, "goal met: pass": `Tally.cfg` and `Tally.live.cfg`. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Hints: `HINTS.md`, under "09-mx hint 1" to "hint 3". The solution is in `solutions/chapters/09-eventually/exercises/mx-two-clerks-one-tally/`; open it after you have a passing answer of your own.

Done when: `./tla check 09-mx` prints "goal met: pass".
