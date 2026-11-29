---
id: 10-02-ex2
tier: core
minutes: 8
lesson: 10-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10-02-ex2 · Weak fairness by hand

**Tier:** core. **Time:** about 8 minutes.

Lesson 10-02 built weak fairness out of three words: possible, did not happen, continuously. Write it yourself, as an operator on any action, and let TLC compare it with the real thing.

`MCFairLock.tla` extends `FairLock`. `HandSpec` puts your `HandWF` on every `Acquire(p)` and every `Release(p)`, exactly where `WFSpec` puts `WF_vars`. Two cfgs compare them:

- `MCFairLock.cfg` checks that every behavior of `HandSpec` is a behavior of `WFSpec`. If your operator is too weak, this fails.
- `MCFairLock.converse.cfg` checks the other direction. If your operator is too strong, this fails.

1. Run `./tla check 10-02-ex2`. The starter, `[]TRUE`, assumes nothing. Read which cfg fails and what its lasso shows.
2. Fill gap g1 using `ENABLED`, `<<act>>_vars`, `[]` and `<>`. Do not write `WF_` or `SF_`: the exercise is to build the definition, and the cfgs cannot tell whether you copied it.
3. Run the check. Both cfgs must pass, with every action firing and the witness `Contended` reached.

Before you run your answer, predict: if you write the strong fairness hypothesis by mistake, which of the two cfgs fails?

Leave both cfgs and `HandSpec` as they are.

Hints: `HINTS.md`, under "10-02-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/10-fairness/exercises/02-ex2-weak-fairness-by-hand/`; open it after you have a passing answer of your own.

Both cfgs must print "goal met: pass".

Done when: `./tla check 10-02-ex2` prints "goal met: pass".
