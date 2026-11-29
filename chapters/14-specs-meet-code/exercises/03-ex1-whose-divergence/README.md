---
id: 14-03-ex1
tier: warm-up
minutes: 5
lesson: 14-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 14-03-ex1 · Whose divergence?

**Tier:** warm-up. **Time:** about 5 minutes.

A teammate replayed the seed 39 run of `kv.py` and got a rejection at a recovery. Their message: "`kv.py` loses data on restart, opening a bug." The TraceSpec in this folder is the lesson's `KVTrace`, except for `MatchRecover`, which the teammate wrote by hand instead of using `KVStore`'s action.

1. Run `./tla check 14-03-ex1` and read the divergence. Then open `chapters/14-specs-meet-code/impl/fixtures/kv-seed39.ndjson` and read the records around it.
2. Lesson 14-03 named three suspects: the code, the contract, and the bridge (the matchers and the logging). Rule each one in or out. Compare the teammate's `MatchRecover` with `Recover` in `KVStore.tla`, and compare both with what the log says the code did.
3. Fix whichever side is wrong, inside gap g1 only. `KVStore.tla` is the contract; you may not change it to make a replay pass.
4. Run the check again.

`KVTrace.grader.cfg` is the course's test of your fix, on the seed 3 log, in which `kv.py` really did lose an acknowledged put: there, the replay must still be rejected, at the read that shows the loss. A fix that accepts everything fails it. `KVTrace.crash.cfg` replays the hand-written log from exercise 14-01-ex1, whose second crash was never logged: a recovery matcher that may fire while the server is up explains it away, so the replay must be rejected at the second recovery. Leave both files as they are.

Write one sentence in `NOTES.md` for the teammate: whose divergence it was, and how you could tell.

Hints: `HINTS.md`, under "14-03-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/14-specs-meet-code/exercises/03-ex1-whose-divergence/`; open it after you have a passing answer of your own.

All three cfgs must meet their goals: "goal met: trace-accepted" for `KVTrace.cfg`, "goal met: trace-rejected at=3" for `KVTrace.crash.cfg`, and "goal met: trace-rejected at=6" for `KVTrace.grader.cfg`. The line below is the one to look for first; you are done when every one of them appears.

Done when: `./tla check 14-03-ex1` prints "goal met: trace-accepted".
