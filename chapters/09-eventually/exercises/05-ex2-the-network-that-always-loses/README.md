---
id: 09-05-ex2
tier: core
minutes: 8
lesson: 09-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 09-05-ex2 · The network that always loses

**Tier:** core. **Time:** about 8 minutes.

A client sends one request over a network that can lose it, and sends again after every loss. Once a copy gets through, the client is done. The requirement: the request gets through, sooner or later.

1. Run `./tla check 09-05-ex2`. Three of the four cfgs pass, because the property is still `TRUE`. Notice that the network's losses have no limit yet. `MCCountedLink.cfg` already reports `LossesCounted` violated: the starter's `Lose` does not count its losses.
2. Fill gap g2, `EventuallyDelivered`. Run the check: `FlakyLink.live.cfg` should now fail. Is the trace a stutter or a loop? Which actions are in it?
3. The loop is not a bug in the client: a network that loses every copy for ever defeats any client. The requirement needs an assumption about the network. Fill gap g1: `Lose` may fire only while fewer than `MaxLosses` copies have been lost, and it counts the loss.
4. Run the check. Both `FlakyLink` cfgs must pass, with every action firing. `MCFlakyLink.cfg` runs the network with no bound; your property must fail there. `MCCountedLink.cfg` counts your `Lose` steps from outside and checks that `losses` agrees in every state; its witness, `LostEverything`, needs the client to retry after the network has lost every copy it may lose.

Chapter 10 meets a second way to write this assumption, without a counter.

All four cfgs must meet their goals: "goal met: pass" for `FlakyLink.cfg`, `FlakyLink.live.cfg` and `MCCountedLink.cfg`, and "goal met: property EventuallyDelivered" for `MCFlakyLink.cfg`. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Hints: `HINTS.md`, under "09-05-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/09-eventually/exercises/05-ex2-the-network-that-always-loses/`; open it after you have a passing answer of your own.

Done when: `./tla check 09-05-ex2` prints "goal met: property EventuallyDelivered".
