---
id: 04-03-ex1
tier: warm-up
minutes: 5
lesson: 04-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 04-03-ex1 · Only by crossing

**Tier:** warm-up. **Time:** about 5 minutes.

The harbour master's rule for the ferry: it changes banks only by crossing. Boarding and unloading are none of the rule's business. `Ferry.tla` states it as an action property, `SideRule`, with the right action and the wrong subscript.

1. Run `./tla check 04-03-ex1` and read the trace of `Ferry.cfg`. Which step breaks `SideRule`, and does it break the harbour master's rule?
2. Fill gap g1: keep `Cross` in the box, and change only what the property watches.
3. Run the check again. The run also checks `MCFerry.cfg`, which the course wrote: a ferry that can drift, empty, to the other bank. That ferry changes banks without crossing, so your `SideRule` must fail there. A rule that watches nothing would pass. Leave the two `MCFerry` files as they are.

Hints: `HINTS.md`, under "04-03-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/04-stuttering/exercises/03-ex1-only-by-crossing/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Both cfgs must meet their goals: "goal met: pass" for `Ferry.cfg`, and "goal met: property SideRule" for `MCFerry.cfg`.

Done when: `./tla check 04-03-ex1` prints "goal met: pass".
