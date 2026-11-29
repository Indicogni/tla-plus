---
id: rep-06
tier: rep
minutes: 10
revisit: 05-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-06 · First come, first served

**Tier:** idiom rep. **Time:** about 10 minutes. AI is allowed for reps, as for Warm-up and Core practice; it will not make you faster at the thing a rep trains, and a rep it makes green by editing a cfg is not done.

Callers wait on hold in a sequence, oldest first. Write the step where the agent answers.

1. Run `./tla check drills/reps/06-first-come-first-served`. TLC finds no violation, and `./tla` reports `coverage-gap Answer`: the starter's agent never picks up.
2. Fill gap g1 in `CallQueue.tla`: when someone is on hold, the agent answers the caller who has waited longest. Use `Head`, `Tail` and `Append` from `Sequences`. Say what happens to `arrivals`.
3. Run the check. `FirstComeFirstServed` must hold, both actions must fire, and `AllAnswered` must be reached.

Answer the newest caller once, on purpose, with `hold[Len(hold)]` and `SubSeq`. The trace TLC prints is the shortest one that breaks the queue. Before you run it, predict how many callers it needs.

Hints: `drills/HINTS.md`, under "rep-06 hint 1" to "hint 3". The solution is in `solutions/drills/reps/06-first-come-first-served/`; open it after you have an answer of your own. If this felt slow, revisit lesson 05-03.

Done when: `./tla check drills/reps/06-first-come-first-served` prints "goal met: pass".
