---
id: 15-04-ex1
tier: warm-up
minutes: 5
lesson: 15-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-04-ex1 · Replay the claim

**Tier:** warm-up. **Time:** about 5 minutes.

A review comment on `Buffer.tla`, a bounded buffer with `Capacity = 2`:

> When the buffer is full, `Put` still accepts one more item, so the producer can overrun the buffer.

The claim is concrete enough to test. Write it as a script of actions and let TLC try to follow it.

1. Run `./tla check 15-04-ex1`. Both replays stop at once, because the script is empty.
2. Fill gap g1 in `ClaimData.tla`: the claimed behavior from the empty buffer, as a sequence of action names, one per step. Fill the buffer, then add one more.
3. Run the check. `MCClaimAsClaimed.cfg` replays your script on `BufferAsClaimed.tla`, a buffer with no room check: there the script must run to the end, with one item more in the buffer than `Capacity`. `MCClaimReal.cfg` replays it on the real buffer.
4. Read the real replay's trace. How many steps did TLC manage, and which guard refused the next one?

A deadlock is the goal here: the script asked for a step the spec does not allow. Leave the `MC` files and `BufferAsClaimed.tla` as they are.

Hints: `HINTS.md`, under "15-04-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/15-distrust-fluent-specs/exercises/04-ex1-replay-the-claim/`; open it after you have an answer of your own.

Both cfgs must meet their goals: "goal met: violation EndsAsClaimed" for `MCClaimAsClaimed.cfg`, and "goal met: deadlock" for `MCClaimReal.cfg`.

Done when: `./tla check 15-04-ex1` prints "goal met: deadlock".
