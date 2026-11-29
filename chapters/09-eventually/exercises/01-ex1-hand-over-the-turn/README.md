---
id: 09-01-ex1
tier: warm-up
minutes: 5
lesson: 09-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 09-01-ex1 · Hand over the turn

**Tier:** warm-up. **Time:** about 5 minutes.

This is the teammate's traffic light from lesson 09-01. `TrafficLight.cfg` checks the safety properties, including `GreenOnlyFromAllRed` about steps, and passes. `TrafficLight.live.cfg` checks that each direction gets a green light again and again, and fails.

1. Run `./tla check 09-01-ex1`. Read the liveness trace from its last line backwards: which state does the loop go back to, and which direction never appears green in it?
2. Read `Stop` in gap g1. The comment says what it should do. What does it do?
3. Fix the one placeholder line, so that a direction that stops hands the turn to the other one.
4. Run the check again. Both cfgs should pass, with every action firing and the witnesses each cfg names reached.

Before you fix it, write down why the safety cfg passed with the bug in. Which kind of property is "never green both ways", and which kind is "east-west gets a green again and again"?

Both cfgs must meet the same goal, "goal met: pass": `TrafficLight.cfg` and `TrafficLight.live.cfg`. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Hints: `HINTS.md`, under "09-01-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/09-eventually/exercises/01-ex1-hand-over-the-turn/`; open it after you have a passing answer of your own.

Done when: `./tla check 09-01-ex1` prints "goal met: pass".
