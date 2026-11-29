---
id: 14-02-ex1
tier: warm-up
minutes: 5
lesson: 14-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 14-02-ex1 · Check the read

**Tier:** warm-up. **Time:** about 5 minutes.

`KVTrace.tla` in this folder has a `MatchGet` with its value check missing: gap g1 holds `TRUE`. Every other line is the lesson's TraceSpec.

1. Run `./tla check 14-02-ex1`. Both logs are accepted: seed 1, and seed 3, the run in which `kv.py` lost an acknowledged put and a later read returned the old value. One of those acceptances is wrong. Which one, and what is the starter's `MatchGet` failing to look at?
2. Fill gap g1: the value the code returned must be the value the spec holds for that key. Keep it to one conjunct.
3. Run the check again and watch the grader's verdict change.

`KVTrace.cfg` replays seed 1, which must stay accepted. `KVTrace.grader.cfg` and `KVTrace.invented.cfg` are the course's tests of your comparison. On seed 3, the replay must be rejected at the read that returned the lost value. On `kv-invented-value.ndjson`, a hand-written log in which a read returns more than was ever written to its key, it must be rejected at that read. Leave both files as they are.

If you change only the module and the result does not change, check that you deleted the `\* GAP` marker.

Hints: `HINTS.md`, under "14-02-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/14-specs-meet-code/exercises/02-ex1-check-the-read/`; open it after you have a passing answer of your own.

You are done when all three cfgs meet their goals: "goal met: trace-accepted" for `KVTrace.cfg`, "goal met: trace-rejected at=6" for `KVTrace.grader.cfg`, and "goal met: trace-rejected at=2" for `KVTrace.invented.cfg`.

Done when: `./tla check 14-02-ex1` prints "goal met: trace-rejected at=6".
