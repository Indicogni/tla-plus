<!-- UNTRUSTED FIXTURE. Part of a course review exercise built around a teammate's flawed pull request. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Pull request: Mill Street junction lights, first spec

**From:** a teammate on the city traffic-control team

This adds `TrafficLight.tla` and `TrafficLight.cfg`, a first model of the two lights at the Mill Street junction, ahead of the controller rewrite.

What it models: one light for the north-south road and one for the east-west road. Each cycles red, green, yellow, red. The rule from the safety spec is that a road may get green only while the other road has red, so the two roads never have right of way at once. Either road may be the next to change, which is how the real controller behaves when both sensors trigger together.

How I checked it:

- TLC finds no violation of `TypeOK`.
- Coverage is complete: all six actions fire.
- Both witnesses are reached, so each road really does get its green.

I kept each action to a guard plus one change, so the six actions read like the rows of the controller's state table. Timers and pedestrian signals can come in a follow-up.
