---
id: 06-mx
tier: mixed
minutes: 15
lesson: 06-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 06-mx · Names stick

**Tier:** mixed. **Time:** about 15 minutes. Off the core clock: this is on the mastery path.

The team lead states the board's rule differently from `ClaimsHold`: "Once a name is on a task, no step ever changes it." That is not a claim about one state. It is a claim about every step: a pair of states, before and after.

1. Run `./tla check 06-mx`. All three cfgs pass, because the starter's `OwnerSticks` is `TRUE`.
2. Fill gap g1 in `TaskBoard.tla`: `OwnerSticks` says that in every step, a task that has an owner keeps the same owner. Write it so that `PROPERTY OwnerSticks`, already in the cfg, checks it on every step of every behavior, including the steps that do not touch the board.
3. Run the check. Read the trace, and find the step that breaks the rule. Compare it with the trace that breaks `ClaimsHold`.
4. In `NOTES.md`, one sentence: which rule would you rather put in a design review, and why?

The check also runs `MCTaskBoard.cfg`, the course's own test of your property: one pick at a time, so no claim can land on a task that already has a name. Names are still written there, so a property that forbids every change to the board fails. It also runs `MCTaskBoardReuse.cfg`, a board that hands out finished tasks again: a name gets overwritten, but never while its owner is working, so `ClaimsHold` holds there. Your `OwnerSticks` must report a violation there; a restated `ClaimsHold` would not. Leave the `MC` files as they are.

Hints: `HINTS.md`, under "06-mx hint 1" to "hint 3". The solution is in `solutions/chapters/06-concurrency-is-interleaving/exercises/mx-names-stick/`; open it after you have an answer of your own.

All three cfgs must meet their goals: "goal met: property OwnerSticks" for `TaskBoard.cfg` and `MCTaskBoardReuse.cfg`, and "goal met: pass" for `MCTaskBoard.cfg`. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 06-mx` prints "goal met: property OwnerSticks".
