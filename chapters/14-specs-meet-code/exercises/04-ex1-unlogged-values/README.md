---
id: 14-04-ex1
tier: warm-up
minutes: 5
lesson: 14-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 14-04-ex1 · Unlogged values

**Tier:** warm-up. **Time:** about 5 minutes.

`kv-seed1-novalues.ndjson` is the seed 1 run from lesson 14-01, logged by an older build of `kv.py` that wrote puts as `{"op":"put","k":"a"}`, without the value. Gets still carry the value they returned. The TraceSpec in this folder is the lesson's `KVTrace`, and its `MatchPut` still reads `Entry.v`.

1. Run `./tla check 14-04-ex1`. TLC stops with an error, not a verdict. In your terminal, open the file on the `raw log:` line and find the sentence that names a record. What did `MatchPut` ask of it?
2. Fill gap g1: match a put whose value was not logged. The spec allows any value in `Vals`; the TraceSpec cannot know which one the code wrote.
3. Run the check again. Compare the distinct-state count with the replay of the full seed 1 log in lesson 14-01, and explain the difference.

Four short hand-written logs test your matcher. A missing value widens what a put may have written, and nothing else:

| cfg | log | must be rejected at |
|---|---|---|
| `KVTrace.grader.cfg` | `kv-two-reads.ndjson`: two reads of one key disagree, with no put between them | the second read |
| `KVTrace.keys.cfg` | `kv-other-key.ndjson`: a put to `a`, then a read of `b` that sees a value nobody wrote there | the read |
| `KVTrace.lost.cfg` | `kv-put-lost.ndjson`: a read right after a put sees 0, a value no put writes | the read |
| `KVTrace.down.cfg` | `kv-put-while-down.ndjson`: a put acknowledged while the server is down | the put |

Leave the four cfgs and their logs as they are.

Hints: `HINTS.md`, under "14-04-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/14-specs-meet-code/exercises/04-ex1-unlogged-values/`; open it after you have a passing answer of your own.

All five cfgs must meet their goals: "goal met: trace-accepted" for `KVTrace.cfg`, "goal met: trace-rejected at=3" for `KVTrace.grader.cfg`, and "goal met: trace-rejected at=2" for the other three. The line below is the one to look for first; you are done when every one of them appears.

Done when: `./tla check 14-04-ex1` prints "goal met: trace-accepted".
