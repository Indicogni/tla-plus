---
id: 02-04-ex1
tier: warm-up
minutes: 5
lesson: 02-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 02-04-ex1 · Filter second

**Tier:** warm-up. **Time:** about 5 minutes.

`Point` in `Scoreboard.tla` is two conjuncts: the new score is never above 5, and the new score is one more than the old. As a formula, it is right. TLC cannot compute it.

1. Run `./tla check 02-04-ex1`. The summary's "unexpected exception" is TLC's wrapper for an evaluation error, as in 02-01, not a crash. In your terminal, open the file on the `raw log:` line and find the sentence that names an identifier. Which conjunct was TLC evaluating when it stopped?
2. Read the two conjuncts as filters on candidate next states. Which one produces a candidate, and which one only accepts or rejects one?
3. Fill gap g1: keep both conjuncts, in the order TLC needs. Delete both `\* GAP` markers.
4. Run the check again. Then delete the `score' <= 5` line and run it once more. What does the second conjunct do at score 5, and what happens without it? Put the line back.

The cfg also checks `OnePointAtATime`, a claim the course wrote about steps: the score goes up one point at a time or is cleared to 0. You only read its verdict.

Hints: `HINTS.md`, under "02-04-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/02-actions-are-formulas/exercises/04-ex1-filter-second/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 02-04-ex1` prints "goal met: pass".
