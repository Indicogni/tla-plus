---
id: 09-03-ex2
tier: core
minutes: 8
lesson: 09-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 09-03-ex2 · Press means open

**Tier:** core. **Time:** about 8 minutes.

A garage door with a remote. The requirement: "every press of the remote opens the door". A teammate wrote it as

```text
OpensWhenPressed == pressed => <>(door = "open")
```

TLC accepts it with no warning, and it passes. It also passes on a door whose motor stalls and never opens it.

1. Run `./tla check 09-03-ex2`. Four cfgs run. `GarageDoor.live.cfg` checks the real door. `MCGarageDoor.jammed.cfg` checks a door whose motor starts and stalls, so the door drops back shut, and `MCWornGarageDoor.cfg` a door whose motor runs once and never again. `MCGarageDoor.idle.cfg` checks the real door in a house where nobody has to press the remote. All four pass.
2. Write down what the teammate's formula claims about the first state of a behavior. Then read `Init`.
3. Rewrite `OpensWhenPressed` in gap g1 so that it says what the requirement says: every press, not only one in the first state, and an open door, not a door that starts to move.
4. Run the check. The real door must pass, and so must the idle one; both broken doors must fail.

The other doors are the course's checks, in `MCGarageDoor.tla` and `MCWornGarageDoor.tla`. Leave them as they are.

All four cfgs must meet their goals: "goal met: pass" for `GarageDoor.live.cfg` and `MCGarageDoor.idle.cfg`, and "goal met: property OpensWhenPressed" for `MCGarageDoor.jammed.cfg` and `MCWornGarageDoor.cfg`. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Hints: `HINTS.md`, under "09-03-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/09-eventually/exercises/03-ex2-press-means-open/`; open it after you have a passing answer of your own.

Done when: `./tla check 09-03-ex2` prints "goal met: property OpensWhenPressed".
