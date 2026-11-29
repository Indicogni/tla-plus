---
id: 08-01-ex1
tier: warm-up
minutes: 5
lesson: 08-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-01-ex1 · Push into the network

**Tier:** warm-up. **Time:** about 5 minutes.

`ConfigPush.tla` again, with one line of `Push` missing: the version never goes into the network.

1. Run `./tla check 08-01-ex1`. Read the outcome: which action never fires, and why can it not?
2. Fill gap g1: the pushed version joins the set of versions in flight, next to whatever is already there. Delete the `\* GAP` marker on the line you change, or `./tla` reports the gap as unfilled.
3. Run the check. It must pass with every action firing and both witnesses reached: `LatestApplied` and `TwoInFlight`.

Before you run it, predict: is `TwoInFlight` reachable if your push *replaces* the network's contents instead of adding to them? Try it if you are not sure, then put the right answer back.

The check also runs `MCConfigPushGrader.cfg`, the course's own test of your push with three versions: no step may put any version into the network except the one being pushed. Leave that file and `MCConfigPushGrader.tla` as they are. Both cfgs must print "goal met: pass".

Hints: `HINTS.md`, under "08-01-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/08-messages/exercises/01-ex1-push-into-the-network/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 08-01-ex1` prints "goal met: pass".
