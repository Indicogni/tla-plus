<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP3 transfer · Two old questions in new clothes

**Time:** about 5 minutes. No tools. Each probe is a prediction you have already made once, in an earlier chapter, with the surface changed. Commit to an answer and a confidence (60, 75 or 90 %) before you open the answers.

**Probe 1.** A nightly job copies `Rows` rows from a database to a file, one row per step. Two teammates each wrote a model of it. In `CleanExport` the job stops when every row is copied, and `Next` has no disjunct for "finished". In `ShortExport` the guard on the copy step is off by one. Both are checked with deadlock checking on, and TLC reports "deadlock reached" for both. Which job has a bug: which export would leave rows behind if it ran tonight?

- w) Both. Deadlock checking was on, and it fired on both; a clean pass is the only result that clears a job.
- x) Only `ShortExport`. `CleanExport` stops because nothing is left to copy, which is where a job should stop.
- y) Only `CleanExport`. A job that is finished should keep running and wait for tomorrow's rows; stopping is the bug.
- z) Neither can be told from TLC. Both traces end in a state with no possible step, so only a test run against the database could tell them apart.

Your answer: ________  Confidence: 60 / 75 / 90 %

**Probe 2.** A lift serves two floors. Its safety cfg, with `Spec == Init /\ [][Next]_vars` and no fairness, reports some number of distinct states. A teammate adds strong fairness on every lift action and checks a liveness property, "every lit call button goes dark", with a second cfg. Compared with the safety run, how many distinct states does the liveness run report?

- x) Fewer: with strong fairness the lift never idles at a floor while a call is lit, so those idle states are never reached.
- y) The same number.
- z) More: the liveness run explores each state once for every fairness condition, to see whether that condition is met there.

Your answer: ________  Confidence: 60 / 75 / 90 %

Answers: `solutions/checkpoints/CP3-after-12/transfer/PROBE-ANSWERS.md`.
