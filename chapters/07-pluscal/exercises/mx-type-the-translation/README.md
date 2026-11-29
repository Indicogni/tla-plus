---
id: 07-mx
tier: mixed
minutes: 15
lesson: 07-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 07-mx · Type the translation

**Tier:** mixed. **Time:** about 15 minutes. Off the core clock: this is on the mastery path.

A car-rental desk keeps keys in a cabinet; two clerks each hand a key out and put it back. `KeyCabinet.tla` is complete and passes. Its author never wrote a `TypeOK`.

1. Run `./tla check 07-mx`. Five cfgs run. `KeyCabinet.cfg` checks the desk itself. The four `MCKeyCabinet` cfgs check your `TypeOK`, which so far is `TRUE`: TLC warns that it mentions no variables.
2. Read the translation in `KeyCabinet.tla`. List every variable it declares, including the ones the translator added, and say what kind of value each one holds: a set, a function from what to what, a string from which list?
3. Fill gap g1 in `MCKeyCabinet.tla`: `TypeOK`, one conjunct per variable. Delete the `\* GAP` marker.
4. Run the check again.

The same file defines three sloppy versions of the desk, which the course uses to test your `TypeOK`: one writes the string `"none"` for an empty hand instead of the model value `NoKey`, one jumps to a label `"done"` that does not exist, and one puts an empty hand back into the cabinet. Each bug shows up in a different variable. Your `TypeOK` must hold on the real desk and be violated on all three sloppy ones. Without it, the label bug only shows up later, as a deadlock. Leave everything below the gap as it is.

Hints: `HINTS.md`, under "07-mx hint 1" to "hint 3". The solution is in `solutions/chapters/07-pluscal/exercises/mx-type-the-translation/`; open it after you have a passing answer of your own.

All five cfgs must meet their goals: "goal met: pass" for `MCKeyCabinet.cfg` (and `KeyCabinet.cfg` stays as it was), and "goal met: violation TypeOK" for `MCKeyCabinet.nonestring.cfg`, `MCKeyCabinet.lowercase.cfg` and `MCKeyCabinet.emptyhand.cfg`.

Done when: `./tla check 07-mx` prints "5 of 5 checks met their expected outcome".
