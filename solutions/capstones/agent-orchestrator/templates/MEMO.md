<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Memo: the agent orchestrator (model answer)

A model answer, written by the course. Yours should be about this long and no longer.

**To:** the teammate who thinks our integration tests were enough.

## What we checked

We wrote the pipeline as a TLA+ spec: planner, workers, human approval, deploy tool, budget, lost requests, crashes, cancellation. TLC checked every behavior of a small model, two tasks, two workers, a budget of three calls and one crash, for five requirements: no task deployed twice, none without approval, the budget never exceeded, done means deployed and cancelled means not, and every task ends. It also checked that the planner cancels only for its two reasons. TLC found no violation in that model, every action fired, and every witness was reached: a task finished while a retry under its already-run key was still in flight; every task finished after a crash; the whole budget spent with an approved task cancelled undeployed. In the same model TLC found no violation of `Refinement`: each step is a step of the business ledger or changes nothing on it (safety only: the ledger spec has no fairness, so liveness is not carried over).

## The bug a test would have missed

Implementation B keeps the idempotency key on each request instead of on the task. A worker learns that its request was resolved, never whether the deploy ran, so after a timeout it calls again. In B that retry carries a new key, and the tool, doing its job, deploys a key it has never seen. Log `orch_b-seed4` has no lost request and no crash, yet each of `t3`'s two retries carried a new key, and `t3` was deployed three times. Trace validation rejects the log at record 9, the first retry, before any money moves twice. A test catches this only if it retries after the deploy ran; TLC tried every such moment in the model.

## My predictions

Written before the trace cfgs ran. `orch_b-seed4`: rejected at the second `"ran":true` for `t3`. Seed 177 of the agent: rejected at the deploy after the cancel. Seed 14: accepted.

## The two implementations

<!-- lint-allow: number reason=records 9, 13 and 19 are the @expect lines of MCOrchestratorTrace.b4.cfg, .nodedupe.cfg and .agent177.cfg in solutions/capstones/agent-orchestrator/spec/ -->
`orch_a-seed2` is accepted, including a crash in the middle of a task and a retry that the tool recognised. `orch_b-seed4` is rejected at record 9, the retry with a fresh key, one record before the deploy I predicted: the TraceSpec pins the key on every `call`, so it refuses the record where the code goes wrong, not the one where the money goes. A has one accepted log; the contract's acceptance asks for seeds CI picks before it ships. B is rejected on its first committed log and should not ship.

## The AI handoff

We gave the contract to a coding agent. Its planner is good work, mostly: keys in the durable row, budget counting retries, stateless workers.

<!-- lint-allow: number reason=record 19 is the @expect of MCOrchestratorTrace.agent177.cfg; record 3 is the @expect of MCOrchestratorTrace.preapproved.cfg; the counterexample is MCMutants.M5.cfg's trace -->
- **What the spec caught.** The agent's log for seed 177 is rejected at record 19: the planner cancels `t2` while a retry for it is still on its way. The next record is that retry deploying. We would have paid for a task we had cancelled. I predicted the deploy; the TraceSpec checks `Cancel`'s guard on every `cancel`, so it refuses the cancel.
- **What no log showed.** A `PREAPPROVED` set that lets tasks skip human approval. It is empty in every run, so no log could show it; we found it by reading the code against the contract. A run in which a preapproved task makes a call is rejected at that task's first call: with `PREAPPROVED = {"t1"}`, seed 14 is rejected at record 3.
- **What the agent asked us to change.** Remove the in-flight condition from `Cancel` in the spec, because "the tool drops requests for cancelled tasks". The contract promises no such behaviour, and the simulator, which models the contract's tool, runs the request. We made the change in a copy of the spec (`MCMutants.M5.cfg`). TLC's counterexample is {{fact solutions/capstones/agent-orchestrator/spec/MCMutants.M5 trace_states}} states long: `t1` is approved and makes all three calls under key 1, and the first two are lost. With `spent = 3`, `wire = {<<t1, 1>>}` and `seen = {}`, the planner cancels `t1`; then `Execute(t1, 1)` runs, and `effects[t1]` goes from 0 to 1. Relying on an unstated tool feature is drift. We said no, asked for the one-line code fix, and raised the tool's behaviour with its owner as a question to confirm, not as a reason to weaken `Cancel`.
- **What we tightened.** The contract now says the planner may not rely on the tool discarding requests for cancelled tasks, and that only a human's approval record approves a task.

## What this does not buy us

<!-- lint-allow: number reason=record 13 is the @expect of MCOrchestratorTrace.nodedupe.cfg -->
The spec assumes the tool deduplicates by key and that an expired request never runs; if either is false, our results do not apply. The first can be seen breaking: with deduplication switched off, the correct planner's run deploys `t1` twice, and the TraceSpec rejects it at record 13, where the tool runs key 1 a second time. No planner code can prevent that. TLC searched a small model, and a bug that needs three tasks or two crashes was out of its reach. Trace validation covers the runs that happened, nothing else. And none of this says whether the agents write good code: it checks the harness, not the language models inside it.
