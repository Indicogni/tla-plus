---
id: 05-mx
tier: mixed
minutes: 20
lesson: 05-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05-mx · Key cabinet

**Tier:** mixed. **Time:** about 20 minutes. Off the core clock: this is on the mastery path.

The key cabinet at a site office. Staff take a key from its hook and hang it back later, and nobody carries two keys. A teammate's model passes: no invariant fails, `./tla` reports every action fired (it counts steps that change nothing), the witness is reached, and the action property `HolderReturns` holds. Their cfg ends with one line they added "because TLC kept complaining".

1. Run `./tla check 05-mx`. The teammate's cfg passes. The course's cfg, `KeyCabinet.grader.cfg`, has the same checks without that last line, plus `ReturnHangsKey`, and reports something else. Read its trace.
2. Decide whether the teammate's line is a reason about the cabinet. Fill gap g1 in `KeyCabinet.cfg` accordingly.
3. Fill gap g1 in `KeyCabinet.tla`: only the person carrying key `k` can hang it back.
4. Run the check until both cfgs pass.

Leave `KeyCabinet.grader.cfg` as it is. The grader cannot see your decision about the teammate's line: once `Return` is right, `KeyCabinet.cfg` passes with the line or without it, and only the course's cfg checks the cabinet with deadlock checking on. Decide by the reason, not by the result.

Hints: `HINTS.md`, under "05-mx hint 1" to "hint 3". The solution is in `solutions/chapters/05-just-enough-set-theory/exercises/mx-key-cabinet/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Both cfgs must meet their goals, each in its own block of output: "goal met: pass" for `KeyCabinet.cfg` and for `KeyCabinet.grader.cfg`. Read each block's goal line, not only the last line.

Done when: `./tla check 05-mx` prints "goal met: pass".
