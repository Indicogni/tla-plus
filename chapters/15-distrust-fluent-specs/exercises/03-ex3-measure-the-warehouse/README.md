---
id: 15-03-ex3
tier: stretch
minutes: 40
lesson: 15-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-03-ex3 · Measure the warehouse

**Tier:** stretch. **Time:** about 40 minutes.

In 15-ai8 you judged someone else's invariants for a queue you already knew. Here nobody has written the properties yet. The system is new, the mutants break it in new ways, and the requirements are yours to find. Use the checklist you wrote in `NOTES.md` under 15-03.

The system is `Warehouse.tla`: orders reserve units from a shelf, share one packing bench, and ship. A reservation can lapse, and an open order can be cancelled. It comes with two invariants of the course's, `NeverOversold` and `OnePacking`, and they are not enough: some of the five hand mutants in `MCMutants.tla` get past both. Each mutant changes one action in one realistic way.

1. Run `./tla check 15-03-ex3`. Your cfg stops on a constant with no value, and the five mutant cfgs pass, because `Safety` is `TRUE`.
2. Read each mutant against the real action it replaces. For each one, write in plain words the sentence about the warehouse it breaks: "a unit is never ...", "the bench is never ...". Those sentences are your requirements.
3. Fill gap g1 in `WarehouseProps.tla`: `Safety`, one state predicate, true of the real warehouse and false of every mutant. You may use the definitions in `Warehouse.tla`.
4. Fill gap g1 in `WarehouseProps.cfg`: the specification, constants big enough to matter (say why in a comment), `TypeOK` and `Safety`.
5. Run the check until your cfg passes with full coverage and the witness `TruckFull`, and each mutant cfg reports a violation of `Safety`. `WarehouseProps.grader.cfg` checks your `Safety` with other constants; it must pass too.
6. Measure against the systematic mutants, from the repository root:

   ```sh
   ./tla mutate chapters/15-distrust-fluent-specs/exercises/03-ex3-measure-the-warehouse/Warehouse.tla --props WarehouseProps --cfg chapters/15-distrust-fluent-specs/exercises/03-ex3-measure-the-warehouse/WarehouseProps.cfg
   ```

   Give each survivor a verdict: a gap in your properties, or a change that does not matter. One survivor is a real bug that no invariant about the warehouse's states can catch. Find it, and name the check that does catch it.

Leave `Warehouse.tla`, `MCMutants.tla`, its cfgs and `WarehouseProps.grader.cfg` as they are.

Hints: `HINTS.md`, under "15-03-ex3 hint 1" to "hint 3". The solution is in `solutions/chapters/15-distrust-fluent-specs/exercises/03-ex3-measure-the-warehouse/`; open it after you have a passing answer of your own.

Every cfg must meet its goal: "goal met: pass" for `WarehouseProps.cfg` and `WarehouseProps.grader.cfg`, and "goal met: violation Safety" for `MCMutants.a.cfg` to `MCMutants.e.cfg`. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 15-03-ex3` prints "goal met: pass".
