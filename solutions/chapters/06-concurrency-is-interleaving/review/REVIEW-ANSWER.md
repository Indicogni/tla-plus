<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 06-review · Answer

**The flaw.** `Fail` does not give the slot back: it records the failure and sends the pipeline back to `"idle"`, but leaves `locked` as `TRUE`. After one failed deploy, nobody can ever take the slot again. TLC reported exactly that as a deadlock, and `CHECK_DEADLOCK FALSE` hid it.

**How TLC shows it.** `DeploySlot.fixed.cfg`, which keeps deadlock checking on, reports a deadlock, and its trace is short: a pipeline takes the slot, its deploy fails, and both pipelines are idle with the slot still taken. That last state does look like the PR's "quiet period", both pipelines idle, until you read `locked`. An idle pipeline in front of a free slot can always take it, so a quiet period is never a deadlock; this state is one only because the slot is taken by nobody. The teammate's checks were all true, and none of them could see it: `OneAtATime` is a claim about two pipelines deploying, and a production line where nobody can deploy satisfies it perfectly. The fixed cfg's second witness, `AfterFailure`, is not reached in the teammate's spec for the same reason.

**The fix.** Add `locked' = FALSE` to `Fail` (and drop its `UNCHANGED locked`), and delete `CHECK_DEADLOCK FALSE` and its comment from the teammate's cfg, as the solution's `DeploySlot.cfg` does. Both cfgs then pass with all three actions firing and both witnesses reached. A fix that removes `Fail` from `Next` also ends the deadlock, and does not pass: the fixed cfg's `@coverage` line names `Fail`, and `./tla` reports that it is not an action of `Next`.

A "janitor" also passes both cfgs: a new action that frees the slot whenever both pipelines are idle, with `Fail` left as it is. It is the wrong fix. It adds a mechanism the real platform does not have, and after every failure the slot sits taken by nobody, with both pipelines idle, until the janitor's step happens to run. A reviewer should ask for the one-line release in `Fail`, the same release `Succeed` already does. The graders cannot tell these two fixes apart; the review comment can.

**A review comment.**

> `Fail` never releases the deploy slot, so after the first failed deploy no pipeline can ever deploy again; the deadlock TLC reported is that state, not a quiet period (look at `locked` in the last state). I found it by running the cfg with deadlock checking on and reading the trace: take the slot, fail, stuck. Please release the slot in `Fail`, as `Succeed` does, and drop `CHECK_DEADLOCK FALSE`; with that change TLC finds no deadlock in the two-pipeline model, and a deploy after a failure is reachable.
