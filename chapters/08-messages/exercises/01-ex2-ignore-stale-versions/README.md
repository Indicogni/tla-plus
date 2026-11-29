---
id: 08-01-ex2
tier: core
minutes: 8
lesson: 08-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-01-ex2 · Ignore stale versions

**Tier:** core. **Time:** about 8 minutes.

The replica from the lesson applies whatever arrives, and `FinalIsLatest` fails when version 2 overtakes version 1. Fix the replica, not the network: the set stays a set.

1. Run `./tla check 08-01-ex2` and read the trace. Which step should the replica have refused?
2. Change gap g1, and only the line that sets `current`, so that `FinalIsLatest` holds however the versions arrive.
3. Run the check until it passes with both witnesses, `LatestApplied` and `AllDelivered`.

A tempting fix adds a guard so that `Apply` is not possible for a stale version at all. Try it and read what TLC says. Then explain, in one sentence, why a stale message still has to be taken out of the network.

The check also runs `MCConfigPushGrader.cfg`, the course's own test of your replica with three versions: it holds only versions that were pushed and have arrived, it applies every version newer than the one it holds, and it never moves to an older version. Leave that file and `MCConfigPushGrader.tla` as they are. Both cfgs must print "goal met: pass".

Hints: `HINTS.md`, under "08-01-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/08-messages/exercises/01-ex2-ignore-stale-versions/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 08-01-ex2` prints "goal met: pass".
