<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP3 transfer · Answers

Compare these with your first answers to the original prompts, and note both results next to each other: nothing records them for you. A probe you got right in the chapter and wrong here is the one to revisit.

**Probe 1** re-poses 09-05 a (two buffers that both report a deadlock). **Answer: x) Only `ExportA`.**

TLC reports the same thing for both, a state with no possible step, and the story behind it differs. `ExportB` stops with every row copied: that is termination, and being unable to leave the finished state is the point of finishing. `ExportA`'s guard fails one row early, so it stops with a row still to copy. The liveness check tells them apart: with fairness on the copy step and deadlock checking off, `ExportB.live.cfg` finds no violation of "eventually every row is copied", and `ExportA.live.cfg` reports it violated, on a trace that stops one row short and stutters for ever. `ExportA.cfg` and `ExportB.cfg` show the two deadlock reports.

- w) A deadlock report says that a state has no possible step, not that the state is wrong. Look at where each trace stops before you call it a bug: a job with nothing left to do has to stop somewhere.
- y) `ExportB`'s model is missing a statement, not a case of the job. A `Finished` disjunct (a step that changes nothing, allowed once the job is done) would tell TLC the end is intended and stop the deadlock report, which is useful, but its absence loses no rows. `ExportA` lacks the same disjunct, and also loses a row.
- z) TLC can tell them apart. Read the last state of each trace: `ExportB` stops with every row copied, `ExportA` with one still owed. And the liveness cfgs separate them without your reading anything: one finds no violation, the other reports one.

**Probe 2** re-poses 10-03 b (the lock with strong fairness). **Answer: y) The same number.**

TLC builds the reachable states from `Init` and `Next` alone. Fairness adds no reachable state: it decides which infinite paths through the states count as behaviors. TLC checks it, during the run and at the end, on a behavior graph built over the same states (each paired with a state of the property's tableau), so the distinct-state count it reports is unchanged. Run `./tla check solutions/checkpoints/CP3-after-12/transfer` and compare the `model check:` lines of `TwoFloorLift.cfg` and `TwoFloorLift.live.cfg`: the distinct-state counts are equal, and the liveness run finds no violation of `CallsAnswered`.

- x) Which state would be gone? A state where the lift idles with a call lit is also on behaviors where it answers the call a moment later. Fairness throws out behaviors that idle for ever, not the states they pass through.
- z) TLC does more work to check liveness, and that work is real: chapter 12 explains why liveness costs more. But the extra work is bookkeeping over the states it already has, not new states, and the distinct-state count does not include it.
