---
id: 11-05-ex2
tier: core
minutes: 8
lesson: 11-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 11-05-ex2 · Remember the flags

**Tier:** core. **Time:** about 8 minutes.

`FlagClient.tla` is a feature-flag server and one app with a cache. It keeps only current values. `Rollout.tla` is the promise: the app may run with any value that was ever published, however old. To say "ever", `Rollout` keeps `published`. Like the lesson's `LazyKV`, the client throws away exactly what the promise talks about.

1. Run `./tla check 11-05-ex2`. `RStep` fails within a few steps. Read the trace and find the value that disappears from the shadow.
2. In `HistoryFlagClient.tla`, fill gaps g1 and g2: a history variable `everPublished` that starts with what `Rollout`'s `published` starts with, and that a publish adds to. No other action changes it.
3. Fill gap g3: map `published` to your history variable.
4. Run the check until it passes with every action firing and `ShadowBothPublished` reached.

Before you finish, read your three `H` actions and confirm that no guard and no other variable's update reads `everPublished`. If one did, the pass would be about a different client.

Leave `FlagClient.tla` and `Rollout.tla` as they are.

Hints: `HINTS.md`, under "11-05-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/11-refinement/exercises/05-ex2-remember-the-flags/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 11-05-ex2` prints "goal met: pass".
