---
id: 16-04-ex1
tier: warm-up
minutes: 5
lesson: 16-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 16-04-ex1 · Notes keep their taint

**Tier:** warm-up. **Time:** about 5 minutes.

The lesson's router, with the label rule for notes left open. The starter labels every note trusted.

1. Run `./tla check 16-04-ex1` and read the trace. Where does web content change its label?
2. Fill gap g1 in `TaintRouting.tla`: the label the harness gives a note written from message `m`. The harness can read labels, not origins.
3. Run the check again. It must pass, with every action firing and all three witnesses reached, including a trusted note of the user's own request. The check also runs `MCTaintRouting.cfg`, the course's check that your label does not depend on `origin`. Leave the two `MCTaintRouting` files as they are.

Hints: `HINTS.md`, under "16-04-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/16-specifying-agentic-systems/exercises/04-ex1-notes-keep-their-taint/`; open it after you have a passing answer of your own.

Both cfgs must meet the goal "goal met: pass".

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 16-04-ex1` prints "goal met: pass".
