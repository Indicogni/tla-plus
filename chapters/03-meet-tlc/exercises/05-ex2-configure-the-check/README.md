---
id: 03-05-ex2
tier: core
minutes: 8
lesson: 03-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 03-05-ex2 · Configure the check

**Tier:** core. **Time:** about 8 minutes.

A teammate's thermostat passes with their cfg, `Thermostat.cfg`. That cfg names `TypeOK` and nothing else.

1. Run `./tla check 03-05-ex2`. It checks two cfgs. The teammate's passes: open it and write down what it checked. The second, `Thermostat.grader.cfg`, is the course's check of your work, and it already fails. Leave that file alone.
2. Fill gap g1 in `Thermostat.cfg` so that TLC also checks the requirement, `Comfortable`. Run the check: read the counterexample.
3. Fill gap g2 in `Thermostat.tla`: the room cools only while it is above the bottom of the comfort band. Run the check again.

Both gaps must be filled. If you fix only the spec, the teammate's cfg still never names the requirement; if you fix only the cfg, you have a red check and a bug. `./tla` cannot tell whether you filled g1: deleting its `\* GAP` line without adding an `INVARIANT` line also passes, and the grader checks only the spec. Check g1 yourself.

Hints: `HINTS.md`, under "03-05-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/03-meet-tlc/exercises/05-ex2-configure-the-check/`; open it after you have a passing answer of your own.

Both cfgs must print "goal met: pass". If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 03-05-ex2` prints "goal met: pass".
