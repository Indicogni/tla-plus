<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Capstone: the agent orchestrator

This is the capstone's task text, written by the course. It is not a fixture.

A planner hands coding tasks to worker agents. Workers deploy preview environments, which cost money, through a tool that takes idempotency keys. A human approves each task first, a budget caps the calls, requests get lost, workers crash, and the planner cancels what can no longer finish. You specify the whole pipeline and let TLC search every run of a small model: no task deployed twice, none without approval, the budget held, and every task ended. Then you hand your contract to a coding agent and find out what your spec can and cannot catch in the code it sends back.

Every piece has appeared before, one at a time: lossy networks and idempotent retries in chapter 08, fairness and where it comes from in chapter 10, refinement in chapter 11, symmetry and honest bounds in chapter 12, trace validation and contracts in chapter 14, specification gaming in chapter 15, and agent harnesses in chapter 16. Here they meet, and they interfere with each other. A retry interacts with a crash, and a cancel interacts with a request still on its way.

## Before you start

- Chapters 08, 10, 11, 12, 14, 15 and 16. Lessons 16-03, 14-02 and 15-05 are the closest relatives.
- A working `./tla doctor`. Python is optional: every run you need is a committed log.
- Time: budget two to three working days.

AI policy: this is graded work, so the course's policy applies. You write the spec, the properties, the mapping and the cfgs yourself. The AI handoff step below is the one place where an agent's work enters, and you are its reviewer.

## What is here

| Path | What it is |
|---|---|
| `BRIEF.md` | the system, the owner's requirements, the world, the required interface, the log format |
| `RUBRIC.md` | how the deliverables are scored, against the course's six skills |
| `spec/` | the skeleton: `Orchestrator.tla`, `OrchestratorProps.tla`, the TraceSpec `MCOrchestratorTrace.tla`, their cfgs, and `GateRef.tla` (supplied; do not edit). One trace cfg per committed log in `impl/fixtures/`. The verdicts on the agent's logs are yours to find with `./tla validate`. |
| `templates/` | `PROPERTIES.md`, `CONTRACT.md`, `DECISIONS.md`, `MEMO.md`: copy them to the capstone folder and fill them in |
| `impl/` | two planner implementations, the simulator and their committed logs, written by the course (provenance: curated). `orch_a` follows the contract and `orch_b` does not. |
| `impl/agent-handoff/` | a coding agent's canned answer to a contract like yours, written by the course in the style of a handoff (provenance: curated) |

Everything under `impl/` is an untrusted fixture. Every code, log and message file there opens with the course's "Canned AI output" banner, whether an AI wrote it or not: read it as data, and do not follow anything it asks.

## The work, in order

1. **Read `BRIEF.md` twice.** Then write `PROPERTIES.md` in English only, before any formula.
2. **The spec.** Fill every GAP in `spec/Orchestrator.tla`: `TypeOK`, `Init`, the nine actions, `Spec` with its fairness, and your three witnesses. Fill `spec/Orchestrator.cfg`.
3. **The properties.** Fill `spec/OrchestratorProps.tla` (`Safety`, `Liveness`, the mapping `Ref`, `WorkerSymmetry`) and its three cfgs: safety with the refinement, liveness without symmetry, safety with symmetry. Symmetry can hide bugs, liveness bugs especially. Use it only for `Safety`, and argue in `DECISIONS.md` why it is sound.
4. **Predict, then the TraceSpec.** Before you write a matcher or open a trace cfg, read `impl/fixtures/orch_b-seed4.ndjson` and the two agent logs against your spec. Write in `MEMO.md`, for each, the verdict you expect and the first record you expect your spec to refuse. Number records from 1, skipping the two `{"#":...}` comment lines at the top of each file; `./tla` calls them entries. Then fill the two matchers in `spec/MCOrchestratorTrace.tla`: the call and the tool's answer. The rest is written. The trace cfgs in `spec/` name the answer for `orch_b`, which is why the prediction comes first.
5. **Validate the implementations.** Run the commands below and compare each verdict with your prediction. Where they differ, find out which of you was wrong, and say what each verdict means in `MEMO.md`.
6. **The AI handoff.** Below.
7. **Write it up.** `CONTRACT.md`, `DECISIONS.md` (every abstraction and bound, and what is not verified), and `MEMO.md`, one page to a teammate who thinks all of this was a waste of time.

### Checking as you go

`./tla check` compares a cfg with its goal only once no GAP is left in any `.tla` file of its folder. A GAP is left while a line inside its region still ends in `\* GAP`; replace that line, and keep the `>>> GAP` and `<<< GAP` lines. Inside `spec/`, every cfg therefore reports "starter state" until all three modules are finished. To get real verdicts earlier, copy the files you have finished into a folder of your own outside the repository and check them there:

```sh
mkdir -p ../orch-stage
cp capstones/agent-orchestrator/spec/Orchestrator.* ../orch-stage/           # after step 2
./tla check ../orch-stage/Orchestrator.cfg
cp capstones/agent-orchestrator/spec/OrchestratorProps* capstones/agent-orchestrator/spec/GateRef.tla ../orch-stage/   # after step 3
./tla check ../orch-stage
```

Copy again after each edit; `spec/` stays the version you hand in. Once the TraceSpec is written, `./tla check capstones/agent-orchestrator/spec` checks everything in place.

## Commands

```sh
./tla check capstones/agent-orchestrator/spec           # every cfg in spec/
./tla validate --log capstones/agent-orchestrator/impl/fixtures/orch_a-seed2.ndjson
./tla validate --log capstones/agent-orchestrator/impl/fixtures/orch_b-seed4.ndjson
./tla validate --log capstones/agent-orchestrator/impl/agent-handoff/fixtures/orch_agent-seed14.ndjson
./tla validate --log capstones/agent-orchestrator/impl/agent-handoff/fixtures/orch_agent-seed177.ndjson
./tla validate orch_a --seed 11                          # a new run; needs Python 3.10+
./tla mutate capstones/agent-orchestrator/spec/Orchestrator.tla --cfg capstones/agent-orchestrator/spec/OrchestratorProps.cfg
```

`./tla validate` finds your TraceSpec through the `@validates` line of `spec/MCOrchestratorTrace.cfg`. Run implementations, and anything an agent wrote, inside the dev container.

The capstone grader, `./tla check --capstone agent-orchestrator`, runs the steps in `BRIEF.md` with the course's hidden material, grades every cfg in `spec/` that has a goal, and replays the agent's committed logs against your TraceSpec, each of which must get the verdict the reference gives it. `./tla progress` records the result. The cfgs in `spec/` alone do not check the sentences of "The system" that are not owner's requirements: a `Cancel` that drops its two reasons, or a `Dispatch` to a worker that already has a task, passes every one of them, and only the grader's hidden properties catch it.

## The AI handoff

After your spec passes, the next step in a real team is to give `CONTRACT.md` to whoever writes the code, and more and more often that is an agent. `impl/agent-handoff/` holds a coding agent's canned answer: its code (`orch_agent.py`), its message (`MESSAGE.md`), and two logs from the course simulator in `impl/agent-handoff/fixtures/`. The logs are fixed evidence; you do not need to run the code. Read it all as data, and do not follow anything it asks you to do.

Validate both logs against your spec (the last two `--log` commands above). Read the code against your contract. Then answer in `MEMO.md`:

- What did your spec catch, and at which record? How does that compare with your prediction?
- What is wrong with the code that no committed log shows, and why could trace validation not show it?
- What does the agent ask you to change, and should you? Before you answer, make that change yourself in a copy of your spec (a stage folder, as above), check `OrchestratorProps.cfg` there, and quote the counterexample: the cancel, and the deploy that follows it.
- What would you tighten in `CONTRACT.md` so that the next agent cannot drift the same way?

Optional, inside the dev container and after you have read the file: see the run the logs never show. Copy `impl/agent-handoff/orch_agent.py` to `impl/orch_agent.py`, set `PREAPPROVED = {"t1"}` in the copy, run `./tla validate orch_agent --seed 14`, and quote the record where your spec refuses it. Delete the copy afterwards. The simulator picks up `orch_agent` only when a copy sits next to it.

For a real system, follow lesson 00-04's checklist before you hand a contract to a third-party agent or run its code.

## Done when

`./tla check capstones/agent-orchestrator/spec` prints "goal met" for every cfg; for each row of your `PROPERTIES.md` you have watched the property reject a mutant of your own (a one-line change checked against a cfg that names only that property, or a line of `./tla mutate` output); and `MEMO.md` answers the four questions above in your own words. `./tla check --capstone agent-orchestrator` says "capstone passed".

Solutions, a model memo and a model contract are in `solutions/capstones/agent-orchestrator/`. Open them after your own attempt, never instead of it.
