---
id: 15-mx
tier: mixed
minutes: 15
lesson: 15-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-mx · Fair to the network

**Tier:** mixed. **Time:** about 15 minutes. Off the core clock: this is on the mastery path.

A sender keeps retransmitting one message over a channel that can lose it, until the receiver has it. An assistant added the fairness and said: "With weak fairness on sending and delivering, the message eventually arrives." The cfg disagrees.

1. Run `./tla check 15-mx`. `Retransmit.cfg` passes. `Retransmit.live.cfg` reports that `EventuallyDelivered` is violated. Read the lasso: what does the channel do forever, and why does weak fairness on `Deliver` allow it?
2. Fill gap g1 in `Retransmit.tla`: the fairness under which the message must arrive, and no more than a real channel gives you. Fairness here means a conjunction of `WF_vars` and `SF_vars` of the spec's own actions. You may not put fairness on `Lose`, remove it, or make delivery happen without a copy in flight. And you may not write the goal into the assumption: `Fairness == <>delivered` passes both cfgs, because on this spec it allows exactly the behaviors that deliver, and it assumes the answer instead of deriving it. The check cannot tell that apart from an honest answer; a reviewer can, and this chapter is about being that reviewer.
3. Run the check until both cfgs pass, with every action firing and `Arrived` reached.

Write one sentence in `NOTES.md` about what your fairness assumes of the real network, and how you would find out whether it is true.

Hints: `HINTS.md`, under "15-mx hint 1" to "hint 3". The solution is in `solutions/chapters/15-distrust-fluent-specs/exercises/mx-fair-to-the-network/`; open it after you have a passing answer of your own.

Both cfgs must pass. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 15-mx` prints "goal met: pass".
