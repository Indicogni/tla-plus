---
id: 08-03-ex3
tier: stretch
minutes: 40
lesson: 08-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-03-ex3 · A channel that keeps order

**Tier:** stretch. **Time:** about 40 minutes. Off the core clock: this is on the mastery path.

A blank page, almost. `LossyFifo.tla` names the constants, the variables, the actions and two witnesses; every body is a placeholder. You write the rest, including the cfg.

The channel:

- The sender sends messages 1 to `N` in order, each onto the back of the channel, while the channel holds fewer than `Cap` messages.
- The receiver takes the message at the front and records it in `got`.
- The channel may lose any message in it.
- The channel may duplicate any message in place, while there is room and fewer than `MaxDups` duplications have happened.
- The requirements: `got` never goes down (`OrderKept`), and holds only messages that were sent (`OnlySent`).

Steps:

1. Run `./tla check 08-03-ex3`. Read the starter error.
2. Fill gaps g1 to g8 in `LossyFifo.tla`, then gap g1 in `LossyFifo.cfg`: the spec, the constants, and every invariant worth checking.
3. Run the check until it passes with full coverage and both witnesses: `SawDuplicate` and `SawGap`.
4. Break `OrderKept` on purpose: let the receiver take any message, not only the front one, and confirm TLC catches it. Put it back. Then, from the repository root, run `./tla mutate chapters/08-messages/exercises/03-ex3-lossy-fifo-channel/LossyFifo.tla` and decide, for each survivor, whether it is a gap in your properties or a change that does not matter. A survivor that drops a disjunct of `Next` removes behaviors and adds none, so no invariant can kill it; your coverage check does.

The check also runs four cfgs the course wrote. `MCLossyFifoAnyOrder.cfg` and `MCLossyFifoInvent.cfg` test your two requirements on broken channels: one whose receiver may take a message out of order after the first, and one whose receiver records a message before it is sent. Your `OrderKept` must fail on the first and your `OnlySent` on the second. A requirement that passes there says less than the sentence above it. `MCLossyFifoChannel.cfg` tests your channel: it never holds more than `Cap` messages, it hands messages over in the order they were sent (`GotInOrder`, the course's own copy of the order requirement, checked whatever your cfg names), and it can lose a message from behind another (witness `LostBehind`). `MCLossyFifoChannel.cap3.cfg` runs the same checks with `Cap = 3`, where a copy made in place and a copy put on the back of the channel lead to different records. Leave those seven files as they are.

Hints: `HINTS.md`, under "08-03-ex3 hint 1" to "hint 3". The solution is in `solutions/chapters/08-messages/exercises/03-ex3-lossy-fifo-channel/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

All five cfgs must meet their goals: "goal met: pass" for `LossyFifo.cfg` and both `MCLossyFifoChannel` cfgs, "goal met: violation OrderKept" for `MCLossyFifoAnyOrder.cfg`, and "goal met: violation OnlySent" for `MCLossyFifoInvent.cfg`.

Done when: `./tla check 08-03-ex3` prints "goal met: pass".
