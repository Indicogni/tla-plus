<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The AI handoff: model answer

Record numbers count log records; `./tla validate` skips the two comment records at the top of each file.

## What the spec caught

```sh
./tla validate --log capstones/agent-orchestrator/impl/agent-handoff/fixtures/orch_agent-seed14.ndjson
./tla validate --log capstones/agent-orchestrator/impl/agent-handoff/fixtures/orch_agent-seed177.ndjson
```

Seed 14 is accepted (`spec/MCOrchestratorTrace.agent14.cfg`). The message's claim about that run is true: the trace cfg names `ContractSafety` (your `Safety`) and `ContractRef` (your refinement) besides the acceptance invariant, so both were checked in every state and step of the replay. Seed 177 is rejected at record 19 (`spec/MCOrchestratorTrace.agent177.cfg`, `@expect: trace-rejected at=19`):

```
{"op":"cancel","task":"t2"}
```

<!-- lint-allow: number reason=records 18 to 20 are positions in the committed log orch_agent-seed177.ndjson; record 19 is the @expect of MCOrchestratorTrace.agent177.cfg -->
The spec's state after record 18 has `spent = 5`, the whole budget, and `wire` holding `<< "t2", 4 >>`: record 18 was a retry of `t2` that is still on its way. `Cancel(t2)` requires that no request for `t2` is in flight, so no behavior matches. Record 20 shows what happens next in the real run: the tool runs key 4 (`"ran":true`). The team pays for a preview environment of a task the planner says it cancelled. Requirement 4 ("a task it cancels never is [deployed]") is broken, and so is the refinement: the ledger would need a deploy for a cancelled task.

The cause is one line of `orch_agent.py`: `_can_cancel` checks that the key has not run and forgets the in-flight flag the row already keeps. The docstring gives the reason: "the tool service drops requests for cancelled tasks". The contract promises no such behaviour. The simulator, which models the contract's tool, runs the request (record 20); it cannot tell us what the production tool does. Relying on an unstated tool feature is drift, and the right move is to raise it with the tool's owner as an assumption to confirm, not to weaken `Cancel`.

## What the agent got wrong in its message

- **"An ordering artifact of the log."** No. The simulator is single-threaded and writes records in the order things happen. The cancel came first, then the deploy. Even if the two had happened "at the same time", the deploy of a cancelled task would be the same bill.
- **"Removing the conjunct would make every seed I tried pass."** Probably true, and that is the problem. It is the specification-gaming move from lesson 15-05: change the check, not the code. Make the change yourself before you answer. With the in-flight conjunct gone from `Cancel`, `OrchestratorProps.cfg` fails on `Safety`, and the counterexample always ends the same way: the planner cancels a task while its last call is on its way, and that call then deploys. With the reference's `Cancel`, an approved task may be cancelled only once the budget is spent, so the shortest such story spends all three calls on one task, loses the first two, and cancels with the third in flight: the agent's seed 177 in miniature. The model run is `solutions/capstones/agent-orchestrator/spec/MCMutants.M5.cfg` (`@expect: violation CancelledClean`). The answer to the suggestion is no. The fix belongs in `orch_agent.py`: wait for the in-flight flag to clear before cancelling, as `orch_a.py` does.
- The message is calibrated in the way that makes it believable: the facts in it that you can check are true (seed 14 is accepted, seed 177 is rejected at a `cancel`), and in a sweep of other seeds, which you can rerun with a copy of the agent's planner next to `sim.py`, the rejections the course saw were at a `cancel` too. The conclusion does not follow from the facts.

## What no committed log shows

`PREAPPROVED`. Tasks in that set skip the wait for a human: `_is_approved` returns true for them, and both `ready_to_call` and `call` use it. The message calls it a small addition, "empty by default, so behaviour under the contract is unchanged". It breaks requirement 2 the first time anyone puts a task in the set, and the contract's interface says a deploy needs a human's approval.

Trace validation could not catch it, for a plain reason: no run used it. The set is empty in every simulator run, so every committed log has an `approve` record before every `call`. The optional step in the README produces the run that uses it: with `PREAPPROVED = {"t1"}` in a copy of the planner, `./tla validate orch_agent --seed 14` is rejected at record 3, `t1`'s first `call`, with no `approve` before it, because the spec's `Call` requires `t \in approved` (`spec/MCOrchestratorTrace.preapproved.cfg`, `@expect: trace-rejected at=3`, on the committed log of that run). The check is there; the run is not. `./tla validate` says so itself after every acceptance: "Runs that did not happen were not checked."

Reading the code against the contract caught it. That is the part of acceptance a tool does not do.

## What to tighten in the contract

1. Say that the planner may not rely on the tool discarding requests for cancelled tasks: `Cancel` waits until no request for the task is in flight, whatever the tool does. Whether the tool discards them is a question for its owner, not part of the contract.
2. Say that every approval is a human's `approve` record, and that no configuration, label or flag may approve a task.
3. Make acceptance include a reviewed diff against the contract, and say that validation covers only the runs and code paths that happened.
4. Say that suggestions to relax a guard or a property go to the owner as an issue, with the log that motivated them, and are never part of an implementation's pull request.

The model `CONTRACT.md` in `solutions/capstones/agent-orchestrator/templates/` includes the first two, marked as added after the handoff, and already had the last two.
