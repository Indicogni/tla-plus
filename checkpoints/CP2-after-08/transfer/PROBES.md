<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP2 transfer · Two old questions in new clothes

**Time:** about 5 minutes. No tools. Each probe is a prediction you have already made once, in an earlier chapter, with the surface changed. Commit to an answer and a confidence (60, 75 or 90 %) before you open the answers.

**Probe 1.** A smart-home hub controls four rooms: hall, kitchen, study and bedroom. Each room's heating is `"off"`, `"heat"` or `"cool"`, and the hub stores them as a function, `mode \in [Rooms -> Modes]`. It starts with every room off, and anyone can change any one room's mode at any time. TLC checks `TypeOK`. How many distinct states does it report?

- w) 64: four choices, made three times.
- x) 81: three choices, made four times.
- y) 12: four rooms times three modes.
- z) 4,096: every set of room-and-mode pairs.

Your answer: ________  Confidence: 60 / 75 / 90 %

**Probe 2.** A car park keeps its count of free spaces in a database. Each of its two entry gates lets one car in, and the gate's code makes two calls: it reads the count, then writes back what it read less one. The model is in PlusCal, one process per gate, and gives each call its own label:

```tla
  Check:  seen := free;
  Enter:  free := seen - 1;
```

`free` starts at 10, and each gate runs this body once. Which statement about `free`, once both gates have finished, is right?

- w) It ends at 8 or at 9, and which one depends only on the order of the four steps.
- x) It always ends at 9: both gates read 10, so both write 9.
- y) It always ends at 8: an entry is a read and a write, and nothing can come between them.
- z) It ends at 9 only if both cars reach their gates at the same instant, and at 8 otherwise.

Your answer: ________  Confidence: 60 / 75 / 90 %

Answers: `solutions/checkpoints/CP2-after-08/transfer/PROBE-ANSWERS.md`.
