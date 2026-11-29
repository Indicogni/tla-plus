---
id: 06-05-ex1
tier: warm-up
minutes: 5
lesson: 06-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 06-05-ex1 · A proper end

**Tier:** warm-up. **Time:** about 5 minutes.

`TaskBoard.tla` is the running task board with its `Finished` step missing. The cfg checks only `TypeOK`, and keeps deadlock checking on.

1. Run `./tla check 06-05-ex1`. Read the last state of the `TaskBoard.cfg` trace: is anyone stuck, or is the work done?
2. Fill gap g1: once every worker has gone home, the system may take steps that change nothing. Only then.
3. Run the check. `TaskBoard.cfg` should pass, with every action firing and the board cleared.

The check also runs `MCTaskBoard.cfg`, the course's own test of your `Finished`. In it, one worker never gives up: once the board is full, it stands at `"pick"` forever while the other worker goes home. That is a real stuck state, and TLC must still report it as a deadlock with your `Finished` in the spec. Its goal is "deadlock", on purpose. Leave the two `MC` files as they are.

Hints: `HINTS.md`, under "06-05-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/06-concurrency-is-interleaving/exercises/05-ex1-a-proper-end/`; open it after you have an answer of your own.

Both cfgs must meet their goals: "goal met: pass" for `TaskBoard.cfg`, and "goal met: deadlock" for `MCTaskBoard.cfg`. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 06-05-ex1` prints "goal met: pass".
