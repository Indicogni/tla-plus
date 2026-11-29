---
id: 14-mx
tier: mixed
minutes: 20
lesson: 14-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 14-mx · Staged commit

**Tier:** mixed. **Time:** about 20 minutes. Off the core clock: this is on the mastery path.

A replicated store writes in two phases: a value is first prepared (staged, invisible to readers), then committed (made visible). Its contract, `AtomicKV.tla`, knows nothing of phases: a write takes effect in one step. The store logs three kinds of line, described at the top of `StagedKVTrace.tla`. A commit line names the key but not the value.

1. Run `./tla check 14-mx` and read why every replay stops at the first record.
2. Decide what the TraceSpec needs to check a commit, given what a commit line carries and what `AtomicKV`'s state can hold. Gaps g1 and g2 in `StagedKVTrace.tla` are where the TraceSpec's own state goes: its variables, `vars`, `TypeOK` and `Init`. Change them if your answer needs it, and delete their `\* GAP` markers either way.
3. Fill gaps g3 to g5. A prepare changes nothing that `AtomicKV` can see. A commit is `AtomicKV`'s write, of the value that was prepared for that key. A read changes nothing and sees the committed value.
4. Run the check until `replica-ok.ndjson` is accepted and the other two logs are rejected.

`StagedKVTrace.grader.cfg` replays `replica-stale.ndjson`, from a build in which a commit made the older value visible. Before you look at its verdict, say which record first shows the bug, and which record contains it. `StagedKVTrace.dup.cfg` replays `replica-dup.ndjson`, from a day the network delivered one commit message twice and the replica applied and logged both. Before you run it, decide whether the replay should accept that log, and at which record it should stop if not. Leave both cfgs as they are.

For the notes: which steps of the replica are stuttering steps of `AtomicKV`, what would go wrong if the commit matcher guessed the value, and which earlier chapter's tool is the thing you decided on for gaps g1 and g2?

Hints: `HINTS.md`, under "14-mx hint 1" to "hint 3". The solution is in `solutions/chapters/14-specs-meet-code/exercises/mx-staged-commit/`; open it after you have a passing answer of your own.

All three cfgs must meet their goals: "goal met: trace-accepted" for `StagedKVTrace.cfg`, "goal met: trace-rejected at=3" for `StagedKVTrace.dup.cfg`, and "goal met: trace-rejected at=6" for `StagedKVTrace.grader.cfg`. The line below is the one to look for first; you are done when every one of them appears.

Done when: `./tla check 14-mx` prints "goal met: trace-accepted".
