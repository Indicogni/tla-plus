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
4. Run the check until `HistoryFlagClient.cfg` passes with every action firing and `ShadowBothPublished` reached. The course's `MCHistoryFlagClient.keep.cfg` must pass too: it checks that your history changes nothing the client does, so that the pass is about the real client. A history that blocks a publish the client allows fails it.
5. A new app release runs with a built-in default while its cache holds nothing. `MCHistoryFlagClient.fallback.cfg` checks that client through your mapping, and `RStep` fails again. Before you read the trace, write down whether some other history variable could make it pass, and why.

Leave `FlagClient.tla`, `Rollout.tla`, `MCHistoryFlagClient.tla` and its two cfgs as they are.

Hints: `HINTS.md`, under "11-05-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/11-refinement/exercises/05-ex2-remember-the-flags/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.
All three cfgs must meet their goals: "goal met: pass" for `HistoryFlagClient.cfg` and `MCHistoryFlagClient.keep.cfg`, and "goal met: property RStep" for `MCHistoryFlagClient.fallback.cfg`. You are done when every cfg prints its "goal met" line and none prints "goal not met" or "starter state". The run's last line, "3 of 3 checks met their expected outcome", is no sign of that: the untouched starter prints it too.

Done when: `./tla check 11-05-ex2` prints "goal met: pass".
