---
id: 14-01-ex2
tier: core
minutes: 8
lesson: 14-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 14-01-ex2 · Internal events

**Tier:** core. **Time:** about 8 minutes.

`KVTrace.tla` in this folder is the full TraceSpec from the lesson with one matcher missing: `MatchFlush == FALSE`. `kv.py` logs `{"op":"flush","n":2}` whenever it copies its write buffer to disk, and `KVStore` has no action for that. The cfg is unfinished too: it checks `TypeOK` and nothing else, and leaves deadlock checking on.

1. Run `./tla check 14-01-ex2` and read the outcome. The replay does stop somewhere. Why does TLC call it a deadlock rather than a verdict about the log?
2. Fill gap g1 in `KVTrace.tla`: match a flush record. Decide what a step that `KVStore` cannot see is allowed to change.
3. Fill gap g2 in `KVTrace.cfg`: add the acceptance check from lesson 14-02, and turn deadlock checking off, with a comment that says why the switch hides nothing else in a TraceSpec. Gap g3 in `KVTrace.grader.cfg` needs the same switch: that log must be rejected, and without the switch a rejection is reported as a deadlock.
4. Run the check until the seed 1 log is accepted.

The check also runs `KVTrace.grader.cfg`, on `kv-reorder.ndjson`, a hand-written log from a build whose flush also rewrote memory from the buffer, in the wrong order, so that a read after it returns an older value. A flush matcher that may change the store explains that, and the grader would accept it. There, the replay must be rejected at the read. Apart from gap g3, leave that file as it is.

Hints: `HINTS.md`, under "14-01-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/14-specs-meet-code/exercises/01-ex2-internal-events/`; open it after you have a passing answer of your own.

Both cfgs must meet their goals: "goal met: trace-accepted" for `KVTrace.cfg`, and "goal met: trace-rejected at=4" for `KVTrace.grader.cfg`.

Done when: `./tla check 14-01-ex2` prints "goal met: trace-accepted".
