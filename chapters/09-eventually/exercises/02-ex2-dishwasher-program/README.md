---
id: 09-02-ex2
tier: core
minutes: 8
lesson: 09-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 09-02-ex2 · The dishwasher program

**Tier:** core. **Time:** about 8 minutes.

`Dishwasher.tla` is one run of a dishwasher program: fill, wash, drain, dry, done, and then the machine rests. Two lines from the product sheet need to become temporal formulas.

- `Finishes`: "the program comes to rest in the done stage, and stays there for good."
- `WashLeadsToDry`: "whenever the dishes are being washed, they are dried at some later point."

1. Run `./tla check 09-02-ex2`. Everything passes, because both properties are `TRUE`.
2. Draw the program's one behavior as a lasso. Where is the loop?
3. Fill gaps g1 and g2.
4. Run the check. Five cfgs run. `Dishwasher.live.cfg` must pass. Two broken programs test `Finishes`, which must fail on both: `MCDishwasher.redry.cfg` reaches "done", goes back to "dry", and back to "done", for ever; `MCDishwasher.never.cfg` washes, drains and washes again, for ever, and never reaches "done". Two test `WashLeadsToDry`, which must fail on both: `MCDishwasher.nodry.cfg` goes from "wash" straight to "done", and `MCRinseDishwasher.cfg` dries after its first wash, then washes a second time and stops wet.

If `Finishes` passes on the re-drying program, your formula says "done again and again", not "done for good". If `WashLeadsToDry` passes on the rinsing program, it says "some wash is followed by a dry", not "every wash is". Look again at 09-02's table.

All five cfgs must meet their goals: "goal met: pass" for `Dishwasher.live.cfg`, "goal met: property Finishes" for `MCDishwasher.redry.cfg` and `MCDishwasher.never.cfg`, and "goal met: property WashLeadsToDry" for `MCDishwasher.nodry.cfg` and `MCRinseDishwasher.cfg`. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Hints: `HINTS.md`, under "09-02-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/09-eventually/exercises/02-ex2-dishwasher-program/`; open it after you have a passing answer of your own.

Done when: `./tla check 09-02-ex2` prints "goal met: property Finishes".
