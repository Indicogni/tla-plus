---
id: 16-01-ex1
tier: warm-up
minutes: 5
lesson: 16-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 16-01-ex1 · Let it say anything

**Tier:** warm-up. **Time:** about 5 minutes.

A research assistant's loop: ask the model, run a web search when it asks for one, stop on an answer or when `Budget = 3` model calls are used. In the starter, the model always answers at once. That is not an oracle; it is a wish.

1. Run `./tla check 16-01-ex1`. The starter passes, but `./tla` says `RunSearch` never fires. Before reading on, say why.
2. Fill gap g1 in `ResearchLoop.tla`: the model may return any reply in `Replies`. `"answer"` ends the loop; any other reply runs the search.
3. Run the check again. It must pass with every action firing and both witnesses reached: an answer after a search, and a run that spends its budget without answering.

Hints: `HINTS.md`, under "16-01-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/16-specifying-agentic-systems/exercises/01-ex1-let-it-say-anything/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 16-01-ex1` prints "goal met: pass".
