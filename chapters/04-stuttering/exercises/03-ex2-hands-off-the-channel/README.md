---
id: 04-03-ex2
tier: core
minutes: 8
lesson: 04-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 04-03-ex2 · Hands off the channel

**Tier:** core. **Time:** about 8 minutes.

A television and its remote. The product manager's rule: the channel changes only when someone presses a channel button. `Television.tla` has every action; `ChannelRule` is a placeholder.

1. Run `./tla check 04-03-ex2`. All five cfgs pass, and nothing warns you. TLC printed a warning for a constant invariant in chapter 03. Is there one here?
2. Fill gap g1: write `ChannelRule` as an action property. Decide which action goes in the box and which variable goes in the subscript.
3. Run the check again. `Television.cfg` must pass: your rule may not forbid anything the real television does. The course wrote four more televisions, each with one extra step. In `MCTelevision.cfg`, `MCTelevision.volume.cfg` and `MCTelevision.guide.cfg` a firmware bug changes the channel without a channel button, so your rule must fail on all three. In `MCTelevision.sleep.cfg` a sleep timer switches the television off and turns the volume down, which leaves the channel alone, so your rule must pass. Leave the `MCTelevision` files as they are.
4. Try one wrong answer on purpose, say with `vars` as the subscript, and read which cfg catches it.

Hints: `HINTS.md`, under "04-03-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/04-stuttering/exercises/03-ex2-hands-off-the-channel/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

All five cfgs must meet their goals: "goal met: pass" for `Television.cfg` and `MCTelevision.sleep.cfg`, and "goal met: property ChannelRule" for the other three.

Done when: `./tla check 04-03-ex2` prints "goal met: pass".
