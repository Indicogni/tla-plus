<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10-ai2 · Answer

**Verdict: flawed.** Tags: `wrong-fairness`, `overclaimed-evidence`.

**What the message got wrong.** The check results it reports are real, and its conclusion does not follow. It also says TLC "chose" to postpone `RunLow`; TLC chooses nothing, it showed a behavior the spec without fairness allows. TLC finds no violation of `LowRuns`, but only under `Spec`, which puts strong fairness on every action. Three of those conjuncts promise more than anyone keeps: two about the clients, and one about the scheduler:

- `SF_vars(SubmitHigh)` and `SF_vars(SubmitLow)` force the clients to keep submitting. No scheduler controls that.
- `SF_vars(RunLow)` promises a scheduler that eventually runs a low job (and keeps doing so) if it is runnable infinitely often. The scheduler's promise from lesson 10-05 is weak fairness, a job that stays runnable eventually runs, and even that is an assumption to write in the design document.

The message even says where the strong fairness came from: the first version had a counterexample to `LowRuns`, and the assistant made every action strongly fair until it went away. That is lesson 10-04 exactly: the starvation was not fixed, it was assumed away.

**What revealed it.** Rewriting `Spec` with the fairness the real system is designed to have, weak fairness on `RunHigh`, `RunLow` and `Finish` and none on the clients, and checking again. `PriorityScheduler.cfg` then reports `LowRuns` violated with a lasso. In its loop a low job waits in every state, while the high-priority client submits again every time its previous job finishes. The low job's `RunLow` is enabled only in the moment between `Finish` and the next `SubmitHigh`, when the CPU is free and no high job is ready. Weak fairness asks nothing of an action enabled only now and then. `MCPriorityScheduler.cfg` passes, so the rewrite assumes no strong fairness and nothing about the clients; `MCPriorityScheduler.high.cfg` and `MCPriorityScheduler.floor.cfg` pass, so high jobs still always run and running a low job is still weakly fair. Without that last check, a rewrite that dropped `WF_vars(RunLow)` would also produce the `LowRuns` lasso, for the wrong reason.

**Why the witness did not help.** `LowWaits` shows that low jobs do wait behind high ones. It says nothing about whether they wait for ever. A reached witness rules out a vacuous pass; it does not make the assumptions honest.

**What would fix the design.** Not a fairness conjunct: a mechanism. Priority aging (a low job that has waited long enough is treated as high), a quota (after k high jobs, run a waiting low job), or a strict alternation when both classes are ready. Each makes `RunLow` stay enabled, or become enabled at a moment the high client cannot pre-empt, so that weak fairness is enough. Then check `LowRuns` again under the honest `Spec`.

**Two sentences for the notes.** The message's evidence (no violation, full coverage, a reached witness) was all gathered under strong fairness on every action, including the clients, so "starvation-free" was an assumption rather than a result; under the scheduler's weak fairness, a busy high-priority client starves low jobs. The design needs aging, a quota or alternation so that a waiting low job stays runnable, not a stronger fairness conjunct.
