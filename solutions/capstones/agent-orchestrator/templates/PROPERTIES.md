<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Properties: the agent orchestrator (model answer)

A model answer, written by the course. The formulas are the operators of `solutions/capstones/agent-orchestrator/spec/OrchestratorProps.tla`; `Safety` is the conjunction of the first five. "Kills" names mutants the property rejects when a cfg checks it alone, and every kill named here is a committed cfg, listed in the table after this one. M1 to M10 are the hand mutants in `solutions/…/spec/mutants/`; M11 lives only in `MCMutants.tla`.

| # | Owner's sentence | English | Formula | Kills | Checked by |
|---|---|---|---|---|---|
| 1 | No task is deployed twice. | Each task has at most one real deploy, however many calls were made for it. | `OnceOnly == \A t \in Tasks : effects[t] <= 1` | M1 (a fresh key on every call), M2 (the key is forgotten in a crash) | `OrchestratorProps.cfg`, `.symmetry.cfg` |
| 2 | No task is deployed before a human approved it. | A task with a deploy is in `approved`. The invariant is checked in the state right after the deploy, so "before" needs no history. Since approval is never withdrawn, it gives no false alarms later. | `ApprovedFirst == \A t \in Tasks : effects[t] > 0 => t \in approved` | M3 (a call without approval) | same |
| 3 | The budget is never exceeded. | Calls made, retries included, never pass `Budget`. `TypeOK` says only that `spent` is a natural number, so this row is not a restatement of it. | `WithinBudget == spent <= Budget` | M4 (`<=` in the call guard) | same |
| 4a | A task reported done was deployed. | Done implies exactly one deploy. | `DoneDeployed == \A t \in Tasks : status[t] = "done" => effects[t] = 1` | M6 (done as soon as the call goes out), M9 (done once the request is resolved) | same |
| 4b | A cancelled task is never deployed. | Cancelled implies no deploy, now or later: it is an invariant, so a deploy that lands after the cancel breaks it too. | `CancelledClean == \A t \in Tasks : status[t] = "cancelled" => effects[t] = 0` | M5 (a cancel with a request in flight), M8 (a cancel after the key ran) | same |
| 5 | Every task eventually ends. | For each task, a state where it is done or cancelled eventually comes. | `Liveness == \A t \in Tasks : <>(status[t] \in {"done", "cancelled"})` | M7 (no planner timer on `Cancel`), M10 (no retry loop on `Call`) | `OrchestratorProps.live.cfg` |
| R | The pipeline refines the task ledger. | Seen through the mapping, every step is a ledger step or leaves the ledger unchanged. | `Refinement` (`Ref!Spec`) | M3, M5 | `OrchestratorProps.cfg` |
| C | Not an owner's sentence. `BRIEF.md`, "The system": the planner cancels "for one of two reasons only". | A step that cancels a task starts where the task is unapproved or the budget is spent. The fairness on `Cancel` relies on it. | `CancelReason`, a step property: `[][\A t \in Tasks : status[t] # "cancelled" /\ status'[t] = "cancelled" => t \notin approved \/ spent >= Budget]_vars` | M11 (a cancel for no reason) | `OrchestratorProps.cfg` |

## The runs behind the table

Each cfg below is in `solutions/capstones/agent-orchestrator/spec/`. It swaps one mutant's changed definition (from `MCMutants.tla`, a copy of the definition in `mutants/Mk/`) into the reference and checks the property its header names, alone. Run any of them with `./tla check <path>`; the expected outcome is the cfg's `@expect` line.

| Mutant | Cfg | Rejected by |
|---|---|---|
| M1 a fresh key on every call | `MCMutants.M1.cfg` | `OnceOnly` |
| M2 the key is forgotten in a crash | `MCMutants.M2.cfg` | `OnceOnly` |
| M3 a call without approval | `MCMutants.M3.cfg`, `MCMutants.M3-ref.cfg` | `ApprovedFirst`; the step part of `Refinement` |
| M4 `<=` in the budget guard | `MCMutants.M4.cfg` | `WithinBudget` |
| M5 a cancel with a request in flight | `MCMutants.M5.cfg`, `MCMutants.M5-ref.cfg` | `CancelledClean`; the step part of `Refinement` |
| M6 done as soon as the call goes out | `MCMutants.M6.cfg` | `DoneDeployed` |
| M7 no planner timer on `Cancel` | `MCMutants.M7.cfg` | `Liveness` |
| M8 a cancel after the key ran | `MCMutants.M8.cfg` | `CancelledClean` |
| M9 done once the request is resolved | `MCMutants.M9.cfg` | `DoneDeployed` |
| M10 no retry loop on `Call` | `MCMutants.M10.cfg` | `Liveness` |
| M11 a cancel for no reason | `MCMutants.M11.cfg` | `CancelReason` |

Rows 3, 5 and C each kill a mutant that no other property kills. `MCMutants.M4-rest.cfg` checks M4 against `TypeOK`, every other row and `Refinement`, and passes: only row 3 counts the calls. M7 and M10 change only fairness, so they have exactly the reference's reachable states and steps: no invariant and no step property can tell them from the reference, and only row 5 rejects them. `MCMutants.M11-rest.cfg` checks M11 against `TypeOK`, `Safety`, `Refinement` and `Liveness`, and passes: the ledger lets an approved task be cancelled, and extra cancels only help every task end. M11 has no file in `mutants/` for that reason: a grader cannot demand that a learner's five requirements catch it.

Rows 1, 2, 4a and 4b overlap with row R. The ledger deploys a task at most once, only once it is approved, and never after it is cancelled, so M3 and M5 break the refinement as well (the two `-ref` cfgs). Those rows earn their place by naming the requirement that broke; a failed refinement names only a step.

Row 4b is why M5 needs no history variable. The bad behavior is "cancel, then the in-flight request runs", and the state after the second step already violates the invariant.

## Fairness

| Action | WF or SF | The mechanism behind it |
|---|---|---|
| `Dispatch(t, w)` for some `w`, per task | WF | the planner's scheduling loop: a queued task and a free worker are matched on its next pass |
| `Call(t)` | WF | the worker's own retry loop: while its task is approved, the budget lasts and nothing for it is in flight, it calls again. M10 shows it is needed: an approved task with budget left cannot be cancelled, so without this loop a lost request strands it. |
| `Execute(t, k)` | WF | the tool processes the requests it receives; a request it never receives is a `Lose` step, which disables `Execute`. The tool is not the team's, so this is an assumption, stated in `CONTRACT.md`. |
| `Confirm(t)` | WF | the worker polls the tool for its key until the answer is yes |
| `Cancel(t)` | WF | the planner's timer: a task still unapproved when the deadline fires, or stranded by a spent budget, is cancelled once nothing for it is in flight. `Cancel`'s guard allows those two reasons and no others (row C), so this condition cannot end a healthy task early. |

WF is enough, and TLC agrees: `OrchestratorProps.live.cfg` checks `Liveness` with these five conditions and nothing stronger. The world can disable `Execute` (by losing the request) and `Call` (by crashing the worker), but only finitely often: crashes are bounded by `MaxCrashes`, and every loss costs a call from a finite budget. An action that is disabled only finitely often needs no strong fairness.

WF on `Call` is not fairness on "retry at a bad moment". The bad moment is the world's choice of timing: the timeout fires, and the worker cannot tell whether its request ran. The condition says only that a worker who could call eventually does; it does not say when, and it does not make the first request run or fail.

Actions with no fairness, and why:

- `Approve`: a human may never answer. Fairness here would assume the approver away; the planner's timer (WF on `Cancel`) is what handles them.
- `Lose` and `Crash`: the world's moves. Fairness on them would force failures to happen.
- `Halt`: a stuttering step for the finished pipeline; fairness on it would say nothing.

## Witnesses

| Witness | The state | Why a broken spec could not reach it |
|---|---|---|
| `RetryInFlightAfterRun` | a task is done while a retry under its key, which already ran, is still on its way | needs a call, a run, a retry and a confirmation in that order: `Execute` takes a request off the wire, so a request still on it under a key that ran was sent after the run. A spec without retries, or that keeps the worker from calling again before it confirms, never gets here. Reaching it does not need a repeat to have been recognised already; one is due when the retry lands. |
| `AllDoneAfterCrash` | every task is done, and a worker crashed at some point | a spec whose crash loses tasks, or whose restarted worker cannot finish, never finishes both tasks. The deploy may have come before or after the crash. |
| `CancelledOutOfBudget` | the whole budget is spent, and an approved task was cancelled without deploying | `Cancel`'s guard lets an approved task go only once the budget is spent, so the cancel came after the money ran out. One way: a task whose three requests were all lost. A spec with no budget, or no way to cancel an approved task, misses it. |
