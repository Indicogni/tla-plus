---
id: 03-04-ex2
tier: core
minutes: 8
lesson: 03-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 03-04-ex2 · Spill a cup

**Tier:** core. **Time:** about 8 minutes.

The lesson's model leaves spills out on purpose. This exercise puts one back: `SpillOne` tips exactly one cup out of the big jug.

Before you write it, predict in `NOTES.md`:

- Will `EmptyOrFull` still hold?
- If not, how many states long is the shortest trace that breaks it?
- If nothing stopped TLC, would the spec with `SpillOne` reach more pairs of amounts than the lesson's spec, or the same ones? (The real run stops at the first violation, so its distinct count only says how far it got.)

Then:

1. Fill gap g1: `SpillOne` needs water in the big jug, takes one cup out of it, and leaves the small jug alone.
2. Run `./tla check 03-04-ex2`. Compare the trace and the counts with your predictions.

The goal is met by any spill that breaks `EmptyOrFull`, including one from the wrong jug or one of two cups. Read the `SpillOne` steps in your trace to confirm each takes one cup from the big jug.

If your prediction of the trace was too short, find the state you expected to break the invariant and check `EmptyOrFull` in it by hand.

Hints: `HINTS.md`, under "03-04-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/03-meet-tlc/exercises/04-ex2-spill-a-cup/`; open it after you have a passing answer of your own.

Done when: `./tla check 03-04-ex2` prints "goal met: violation EmptyOrFull".
