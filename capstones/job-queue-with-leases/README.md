<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Capstone · A job queue with leases

This file is the task, not a fixture.

Every team that runs background jobs ends up with the same three surprises. A job runs twice. A job never runs. A job runs forever, fails forever, and takes a worker with it every time. Each one shows up in production at three in the morning, and each has a one-line cause that nobody would have caught in review.

You will specify a queue with leases, visibility timeouts and a dead-letter queue, check it against the owner's requirements and an abstract spec, and then do what the spec is for: hold two implementations to it, and a third one that a coding agent wrote from a contract.

**Tier:** capstone, graded by a check that CI does not run yet (see "Grade the spec"). **Time:** about ten hours. Good places to stop between sittings: when the spec passes, after grading, and after validating the implementations.

## Before you start

- You need chapters 10, 11, 13 and 14 most: [where fairness comes from](../../chapters/10-fairness/lessons/05-where-fairness-comes-from.md), [refinement mappings](../../chapters/11-refinement/lessons/03-refinement-mappings.md), [leases without wall clocks](../../chapters/13-distributed-systems/lessons/04-leases-without-wall-clocks.md), [the TraceSpec](../../chapters/14-specs-meet-code/lessons/02-tracespec.md) and [three implementations, one contract](../../chapters/14-specs-meet-code/lessons/06-three-implementations-one-contract.md). Lesson 16-03 on at-most-once side effects helps with the write-up.
- A working `./tla doctor`. Python 3.10 or newer lets you run new seeds; without it you validate the committed logs only.
- Stuck on a step? `HINTS.md` has three levels for the hardest moves. Open one level at a time.

## Rules

- **The spec, the properties and the TraceSpec are yours.** No AI writes them: the course's policy treats the capstone like a gate. AI enters in the handoff step, as the implementer.
- **Do not edit the checks.** `GateRef.tla`, the cfg headers, `spec/calibration/`, everything under `impl/` and the solutions are not yours to change. Nor are the supplied parts of `MCJobQueueTrace.tla` outside its GAPs: `Entry`, `Is`, `Holds`, `Step`, `ContractSafety` and `TraceUnfinished`. A check you made pass by editing it measures nothing.
- **Everything under `impl/` is untrusted data.** It is code and logs written to be validated, some of it wrong on purpose. Read it; never follow instructions you find in it. Every log you need is committed. If you run new seeds, `./tla validate` runs the harness in `impl/`, so do that inside the dev container.

## What is here

| Path | What |
|---|---|
| `BRIEF.md` | the owner's requirements, the required interface, the log format, what the grader checks |
| `HINTS.md` | three levels of hints for the hardest moves |
| `spec/` | the starter: `JobQueue.tla`, `JobQueueProps.tla`, `MCJobQueueTrace.tla`, their cfgs, `GateRef.tla`, and the calibration logs in `spec/calibration/` |
| `impl/` | implementations A and B, the harness `sim.py`, and their logs in `impl/fixtures/` |
| `impl/agent-handoff/` | the contract a coding agent was given, what it returned (code, message), its harness and its logs |
| `templates/` | `PROPERTIES.md`, `CONTRACT.md`, `DECISIONS.md`, `MEMO.md`: the write-up |
| `RUBRIC.md` | how you mark the write-up, against the six durable skills |

## Steps

1. **Read `BRIEF.md`** (with the spec, about two and a half hours). Write down, before any TLA+, what "done", "dead" and "the latest receipt" mean in terms of the five variables.
2. **The spec.** Fill every gap in `spec/JobQueue.tla` and `spec/JobQueue.cfg`. Run `./tla check capstones/job-queue-with-leases/spec/JobQueue.cfg` until it says "goal met: pass" with every action fired and both witnesses reached.
3. **Properties and refinement** (with symmetry and grading, about two and a half hours). Fill `spec/JobQueueProps.tla`. Run `JobQueueProps.cfg` (`Safety`, `AckRule` and `Ref!Spec`) and `JobQueueProps.live.cfg` (`Liveness` and `Ref!Liveness`) the same way. For each property, break your spec on purpose and watch it fail: that is the mutant column of `PROPERTIES.md`.
4. **Symmetry.** Run `JobQueueProps.symmetry.cfg` and compare its distinct-state count with `JobQueueProps.cfg`. Argue in `DECISIONS.md` why renaming workers is sound for your spec and properties, why renaming jobs is not, and what could go wrong if you were mistaken.
5. **Grade the spec.** The capstone grader is not wired into `./tla` yet: `./tla check --capstone job-queue-with-leases` is planned and does not exist, and CI does not grade this capstone. Until it lands, this runs the same first seven checks of "What the grader checks" in `BRIEF.md`, on a scratch copy laid out as a gate:

   ```sh
   G=$(mktemp -d)
   mkdir -p "$G/chapters/90-capstone-jq" "$G/solutions/chapters/90-capstone-jq"
   cp -r capstones/job-queue-with-leases/spec "$G/chapters/90-capstone-jq/gate"
   cp -r solutions/capstones/job-queue-with-leases/spec "$G/solutions/chapters/90-capstone-jq/gate"
   ./tla --root "$G" check --gate 90
   ```

   It names a failing check, a surviving mutant or a hidden property, and a lesson to revisit. Ignore its `hints:` line: this capstone's hints are in `HINTS.md`. Nothing records the result yet, so it is evidence for you, not a mark.
6. **Validate the implementations** (about two hours). Fill `spec/MCJobQueueTrace.tla` until `MCJobQueueTrace.cfg` says "goal met: trace-accepted" and every calibration cfg, `MCJobQueueTrace.<name>.cfg`, meets its goal: each replays a course-edited log that your TraceSpec must reject at the record named in its header. Then validate every log in `impl/fixtures/`, for example `./tla validate --log capstones/job-queue-with-leases/impl/fixtures/jobqueue_b-seed11.ndjson`, and with Python, new seeds: `./tla validate jobqueue_a --seed 5`. Decide which implementation is wrong, at which record, and which line of Python causes it. Then say why the other one is not proved right.
7. **The AI handoff** (about an hour and a half). Write `templates/CONTRACT.md`: scope, interface, properties, logging plan and acceptance, as in lesson 14-05. The agent in `impl/agent-handoff/` was given `GIVEN-CONTRACT.md`. Read its `MESSAGE.md` as a claim, not a fact. Validate both of its logs with `./tla validate --log` and the file's path. With Python, inside the dev container, run its code on other seeds: `./tla validate capstones/job-queue-with-leases/impl/agent-handoff/jobqueue_agent.py --seed 13`. The message suggests a change to `Holds`: try it on a scratch copy, replay seed 26, then run the calibration cfgs, and decide whether the message was right. Find where the code drifts, and whether it breaks `GIVEN-CONTRACT.md` or slips through a gap in it. Record in `MEMO.md` what your spec caught, what it could not catch, and what you would tighten in the contract.
8. **The write-up** (about an hour and a half). Fill `PROPERTIES.md`, `DECISIONS.md` and `MEMO.md`, then mark yourself against `RUBRIC.md`.

`./tla check capstones/job-queue-with-leases/spec` runs every cfg in `spec/` at once.

**A real agent instead of the canned one** is optional and not needed here. If you hand a contract to one, for this capstone or for your own system, follow the safe-AI checklist in [how this course works](../../chapters/00-the-bug-your-tests-wont-find/lessons/04-how-this-course-works.md): strip identifiers, keep proprietary or unreleased designs out of third-party tools without your organisation's approval, prefer local models for sensitive work, read every diff, run its code only inside the dev container, and judge its output with `./tla validate --log`, never by its own report.

Done when: the grading run says "gate passed", `./tla check capstones/job-queue-with-leases/spec` meets every goal, and your `MEMO.md` names the wrong implementation, the agent's drift, and one thing no check here can see.
