<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-gate-twin · Readings, counted once

**Tier:** twin. **Time:** about 75 minutes. Graded by `./tla check --gate 08 --twin`. No AI for this one: write the spec and the property yourself.

## The requirement

A field sensor uploads readings to a collector over a radio link. The link, in both directions, may lose, duplicate and reorder messages.

The sensor starts with every reading in `Readings` in its outbox. It transmits a reading from its outbox, and keeps retransmitting it, as often as it likes, until a confirmation for that reading comes back. Then it deletes the reading from its outbox.

When a copy of a reading reaches the collector for the first time, the collector counts it, records that it has, and sends a confirmation. When a copy of a reading it has already counted reaches the collector, it counts nothing and sends the confirmation again, in case the first was lost.

The operator's requirement, which you write as `Safety`: **no reading is ever counted twice, and the sensor never deletes a reading the collector has not counted.** Turning that sentence into a formula over the five variables is your job.

The skeleton gives you the constant, the variables, `vars`, `Finished`, `Next`, `Spec` and the witness `AllCounted`. You write `TypeOK`, `Init` and the four action bodies in `Collector.tla`, and `Safety` in `CollectorProps.tla`. Do not rename anything. Model the link as the chapter did: sets, with nothing ever taken out.

## Required interface

| Item | Value |
|---|---|
| Module | `Collector` (in `Collector.tla`) |
| CONSTANTS | `Readings`, the readings (the grader uses the model values `{r1, r2}`) |
| VARIABLES | `outbox`, `uplink`, `confirms`, `stored`, `counted` (meanings in the skeleton's comments) |
| Supplied | `vars`, `Finished`, `Next`, `Spec`, `AllCounted` |
| You write | `TypeOK`, `Init` |
| Actions you write | `Transmit(r)`, `Store(r)`, `Reconfirm(r)`, `Confirm(r)`, each for a reading `r` |
| Property (`CollectorProps.tla`) | `Safety`, a state predicate |

## One thing to expect

Expect this; do not fix it. In this model `Reconfirm` never changes the state: the first confirmation is still in its set, because nothing is ever taken out of a set network (08-02). Write it anyway, as the requirement describes it. It matters once loss is explicit and fairness insists that messages arrive, which is chapter 10's business. `Finished`, supplied, is the step that repeats the last state once there is nothing left to send, so the end of a run is not a deadlock.

## What the grader checks

1. Every name in the table exists.
2. Your own `Collector.cfg` passes, with every action firing and `AllCounted` reached.
3. Hidden invariants about counting, confirmation and retransmission hold on your spec, among them the reference's own type invariant, a check that every run starts as the requirement says, a check that the collector counts only readings that were transmitted, and a check that your `TypeOK` rejects a value of the wrong kind in each variable (a count below zero included).
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: everything counted and confirmed, a reading counted but not yet confirmed, and two readings in flight before either is counted.
6. Your `Safety` holds on the reference spec, and is violated by every hand mutant and every systematic mutant that the reference property catches. A hand mutant that survives is named, with the lesson to revisit.

The grader does not check liveness: nothing here says a reading is eventually counted. That needs fairness, and chapter 10.

Run it from the repository root:

```sh
./tla check --gate 08 --twin
```

Hints: `HINTS.md`, under "08-gate-twin hint 1" to "hint 3". A pass with hint 3 open counts as "passed with help".
