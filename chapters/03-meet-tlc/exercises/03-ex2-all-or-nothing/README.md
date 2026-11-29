---
id: 03-03-ex2
tier: core
minutes: 8
lesson: 03-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 03-03-ex2 · All or nothing

**Tier:** core. **Time:** about 8 minutes.

In this copy, both pours go through one helper, `Poured`, written by a teammate. Every invariant passes, `EmptyOrFull` included, and so does the break-it-on-purpose check `NeverFive`. The cfg also names a witness, `BothFull`.

That last pass is the bug report. Your check was supposed to break, and it did not.

1. Run `./tla check 03-03-ex2`. Note the distinct count and compare it with the run of the same jugs in lesson 03-01.
2. Would the witness `BothFull` be reached with these broken pours? Apply "Choosing a witness" from lesson 03-03: which moves does a state with both jugs full need? Does it need a single pour?
3. Read `Poured`. What happens when the water does not all fit?
4. Fill gap g1 so that a pour moves as much as fits. Run the check: `NeverFive` should now break, with a recipe, and `EmptyOrFull` should hold in every state TLC reached before it stopped.

`BothFull` is a weak witness: two fills reach it, broken pours or not, so it says nothing about pouring. `FiveCups` would be a strong one, because no route to five cups avoids the pours, and here the break-it-on-purpose check `NeverFive` plays that part. Every action, broken pours included, is enabled somewhere, so a coverage check would not object; only a check that needs the real work shows that the work is wrong.

Hints: `HINTS.md`, under "03-03-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/03-meet-tlc/exercises/03-ex2-all-or-nothing/`; open it after you have a passing answer of your own.

Done when: `./tla check 03-03-ex2` prints "goal met: violation NeverFive".
