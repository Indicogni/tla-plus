---
id: 14-06-ex1
tier: warm-up
minutes: 5
lesson: 14-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 14-06-ex1 · Match the write

**Tier:** warm-up. **Time:** about 5 minutes.

`LeaseKVTrace.tla` in this folder is the owner's TraceSpec from the lesson, missing one matcher: `MatchWrite == FALSE`. Read the comment at the top of the module first. Its rule for every matcher is the point of this exercise.

1. Run `./tla check 14-06-ex1`. Implementation A's seed 8 log is rejected. At which record, and why there?
2. Fill gap g1: a granted write is a `Write` step of the contract's spec, `LK!Write`, with the client and the value the log names. Look at `RefuseWrite`, directly below the gap, for how a request is recognised.
3. Run the check again.

`LeaseKVTrace.cfg` replays A's seed 8 log, which must be accepted. `LeaseKVTrace.grader.cfg` is the course's test of your matcher, on C's seed 4 log, where C granted a write after the lease had run out: the replay must be rejected at that write. A matcher that restates the rule as "the holder writes" accepts it. Leave that file as it is.

If you change only the module and the result does not change, check that you deleted the `\* GAP` marker.

Hints: `HINTS.md`, under "14-06-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/14-specs-meet-code/exercises/06-ex1-match-the-write/`; open it after you have a passing answer of your own.

Both cfgs must meet their goals: "goal met: trace-accepted" for `LeaseKVTrace.cfg`, and "goal met: trace-rejected at=9" for `LeaseKVTrace.grader.cfg`.

Done when: `./tla check 14-06-ex1` prints "goal met: trace-accepted".
