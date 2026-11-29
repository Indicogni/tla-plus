---
id: 13-05-ex3
tier: stretch
minutes: 35
lesson: 13-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 13-05-ex3 · How big is big enough?

**Tier:** stretch. **Time:** about 35 minutes.

A teammate removed one condition from `Commit`: the entry being committed no longer has to come from the leader's own term. "A majority holds it, so it is safe." They checked `EagerCommitRaft.tla` with the chapter's bounds, three servers, `MaxTerm = 2` and `MaxLog = 2`, and TLC found no violation.

Your job is to find out whether that pass means anything.

1. Run `./tla check 13-05-ex3`. The teammate's bounds pass.
2. Fill gap g1 in `EagerCommitRaft.cfg`. Keep three servers and choose `MaxTerm` and `MaxLog`. You want the smallest model in which TLC reports a violation of `StateMachineSafety`. Before each run, write down what you expect and why.
3. Read the trace of the smallest model that fails. For each term in it, say what that term contributes. Why could the teammate's model never contain this behavior?
4. In `NOTES.md`, under 13-05, write the claim the teammate was entitled to make, in the course's form: "TLC found no violation of … in the model with …".

Do not change `EagerCommitRaft.tla`. Its missing condition is the subject, not the bug to fix.

Hints: `HINTS.md`, under "13-05-ex3 hint 1" to "hint 3". The solution is in `solutions/chapters/13-distributed-systems/exercises/05-ex3-how-big-is-big-enough/`; open it after you have an answer of your own.

Done when: `./tla check 13-05-ex3` prints "goal met: violation StateMachineSafety".
