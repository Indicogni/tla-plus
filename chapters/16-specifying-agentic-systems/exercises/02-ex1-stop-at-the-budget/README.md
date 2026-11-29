---
id: 16-02-ex1
tier: warm-up
minutes: 5
lesson: 16-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 16-02-ex1 · Stop at the budget

**Tier:** warm-up. **Time:** about 5 minutes.

The lesson's `AgentToolLoop`, with the budget check missing.

1. Run `./tla check 16-02-ex1` and read the trace. What is the agent doing in its last state, and why can nothing happen next?
2. Fill gap g1 in `AgentToolLoop.tla`: when no model call is left, the harness stops the loop, and nothing else changes.
3. Run the check again: no violation, every action firing, both witnesses reached.
4. The check also runs `MCAgentToolLoop.cfg`, the course's check that the harness stops the loop only from the model phase, only with the budget spent, and without changing anything but the phase. Leave the two `MCAgentToolLoop` files as they are.

Hints: `HINTS.md`, under "16-02-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/16-specifying-agentic-systems/exercises/02-ex1-stop-at-the-budget/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1. Both cfgs must meet the goal "goal met: pass".

Done when: `./tla check 16-02-ex1` prints "goal met: pass".
