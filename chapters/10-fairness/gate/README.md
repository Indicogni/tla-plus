<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10-gate · Round-robin printing

**Tier:** gate. **Time:** about 90 minutes. Graded by `./tla check --gate 10`. No AI for this one: write the spec, the properties and the fairness yourself.

## The requirement

An office has one printer and `N` desks, numbered 1 to `N`. Each desk can have at most one job queued. A desk may queue a job whenever it has none queued and none printing. Nobody has to print anything.

Between jobs, while nothing is printing, the printer may go offline to install an update. It comes back online by itself when the update is done. Nothing has to send it offline, and it never goes offline in the middle of a job.

An arbiter shares the printer out round-robin. It always looks at one desk, the desk whose turn it is, starting at desk 1. While the printer is free:

- if the desk whose turn it is has a job queued and the printer is online, the arbiter starts printing it, and the job leaves the queue;
- if that desk has nothing queued, the arbiter moves the turn on to the next desk, from `N` back to 1, whether the printer is online or not.

When a job finishes, the printer is free again and the turn moves on to the next desk, so a desk that queues again straight away waits for everyone else.

The office manager has two requirements, and you write both. `Safety`: **desks are served strictly in turn.** `Liveness`: **every queued job eventually prints.**

`Liveness` needs fairness. Give `Spec` only fairness you can name a mechanism for: on what the arbiter and the printer do, and on the infrastructure only where something real brings it back. No fairness on the desks, and none on going offline. Use weak fairness wherever an action stays enabled until it happens, and strong fairness only where the counterexample under weak fairness shows an action that flickers. For each conjunct, write a comment naming the real mechanism that keeps the promise and what would break it, the way lesson 10-05 does.

## Required interface

| Item | Value |
|---|---|
| Module | `PrinterArbiter` (in `PrinterArbiter.tla`) |
| CONSTANTS | `N` (the grader uses 3) |
| VARIABLES | `waiting`, `turn`, `printing`, `online` |
| Supplied | `Clients`, `Succ(c)`, `vars`, `Next`, the witness `FullHouse` |
| You write | `TypeOK`, `Init`, `Spec`, and the actions `Submit(c)`, `Grant`, `Skip`, `Finish`, `GoOffline`, `GoOnline` |
| Values | `waiting` is a set of desks; `turn` is a desk; `printing` is the desk whose job is printing, or 0 while the printer is free; `online` is a Boolean |
| Properties (`PrinterArbiterProps.tla`) | `Safety`, a state predicate; `Liveness`, a temporal formula |

## What the grader checks

1. Every name in the table exists.
2. Your own `PrinterArbiter.cfg` passes, with every action firing and `FullHouse` reached.
3. Hidden invariants about turns, the queue and the printer being online, and hidden liveness properties about jobs and the printer, hold on your spec, under your `Spec`.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: the last desk printing, the printer free with the turn on a desk that has nothing queued while another desk waits, the printer offline while the desk whose turn it is has a job queued, and the full house.
6. Your `Safety` and `Liveness` hold on the reference spec, and are violated by every hand mutant and every systematic mutant that the reference properties catch. A hand mutant that survives is named, with the lesson to revisit.

**What a pass does not show.** The grader checks that your fairness is enough. It does not check that it is no more than the system has: strong fairness on every arbiter action, or fairness on `Submit`, still passes. So this gate is not a mastery signal for choosing the least fairness. Before you call it done, run this self-check:

1. Replace each `SF_` in your `Spec` with `WF_`, one at a time, and run `PrinterArbiterProps.cfg`. If `Liveness` still passes, the strong fairness was an assumption you did not need: keep it weak.
2. Delete any fairness on `Submit(c)` or `GoOffline`. If `Liveness` still passes, it was never needed. If it fails, your spec is leaning on the desks or on the printer going offline, and that is the bug.
3. For every conjunct that survives, check that its comment names a mechanism and what breaks it. "Check your explanation" for 10-05 in `HINTS.md` is how you grade those comments.

`PrinterArbiterProps.cfg` checks your two properties on your own spec. Run it while you work:

```sh
./tla check chapters/10-fairness/gate/PrinterArbiterProps.cfg
./tla check --gate 10
```

Hints: `HINTS.md`, under "10-gate hint 1" to "hint 3". A pass with hint 3 open counts as "passed with help". The twin, in `twin/`, is the same task in another domain: take it at least a day after a failed attempt here.
