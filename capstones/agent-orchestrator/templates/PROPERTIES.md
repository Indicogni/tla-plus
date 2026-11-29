<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Properties: the agent orchestrator

Template, written by the course. Copy it to `capstones/agent-orchestrator/PROPERTIES.md` and fill it in. Write the English column first, for every row, before any formula.

One row per requirement. "Kills" names a mutant that the property rejects when a cfg checks it alone: a hand mutant you wrote, a systematic mutant `./tla mutate` reported, or a one-line change you describe. Say which cfg showed it. Other properties may reject the same mutant; `Refinement` overlaps several rows. A property that kills nothing is a restatement or vacuous; say which, or delete it. It helps to define each requirement as its own operator and let `Safety` be their conjunction: then a cfg can check one of them alone.

| # | Owner's sentence (BRIEF.md) | English, in your words | Formula (operator in `OrchestratorProps.tla`) | Kills | Checked by (cfg) |
|---|---|---|---|---|---|
| 1 | No task is deployed twice. | | | | |
| 2 | No task is deployed before a human approved it. | | | | |
| 3 | The run never makes more deploy calls than its budget. | | | | |
| 4a | A task reported done was deployed. | | | | |
| 4b | A cancelled task is never deployed. | | | | |
| 5 | Every task eventually ends, done or cancelled. | | | | |
| R | The pipeline refines the task ledger (`GateRef.tla`). | | `Refinement` | | |

## Fairness

For every fairness condition in `Spec`: the action, weak or strong, and the real mechanism that makes it true (a timer, a retry loop, a human process). Then list every action that has no fairness, and why it must not.

| Action | WF or SF | The mechanism behind it |
|---|---|---|
| | | |

Actions with no fairness, and why:

## Witnesses

For each witness in your cfgs: the state it describes, and why only a pipeline that does its job can reach it.

| Witness | The state | Why a broken spec could not reach it |
|---|---|---|
| `RetryInFlightAfterRun` | | |
| `AllDoneAfterCrash` | | |
| `CancelledOutOfBudget` | | |
