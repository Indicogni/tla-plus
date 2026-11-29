<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 06-gate-twin · The warehouse bin

**Tier:** twin. **Time:** about 60 minutes. Graded by `./tla check --gate 06 --twin`. No AI for this one: write the spec and the property yourself.

## The requirement

A warehouse keeps one product in a single bin on a shelf, which starts with `Units` units. Two pickers fill orders from that bin. The bin has a lock, a single flag that one picker at a time can hold.

Each picker repeats the same routine for every order, one line at a time:

1. Wait until the lock is free, then take it.
2. Look in the bin. If a unit is left, go on to pick it; if not, skip the pick.
3. Pick: take one unit out of the bin for the order.
4. Give the lock back, and start again with the next order.

Every numbered line is its own step: the other picker can act between any two of them. Write the routine with a program counter by hand. The pickers never stop: after the bin is empty, they keep checking it for the next order.

The warehouse manager's one requirement, which you write as `Safety`: **the warehouse never picks a unit the bin does not have.** Turning that sentence into a formula over the variables is your job.

The skeleton gives you the variables, `vars`, `Next`, `Spec`, the witness `ShelfEmptied`, and the action names. You write `TypeOK`, `Init`, the four actions in `WarehousePickers.tla`, and `Safety` in `WarehousePickersProps.tla`. Do not rename anything.

## Required interface

| Item | Value |
|---|---|
| Module | `WarehousePickers` (in `WarehousePickers.tla`) |
| CONSTANTS | `Pickers` (the grader uses `{p1, p2}`), `Units` (your cfg uses 2; the hidden checks use 3, so write `Units`, never its value) |
| VARIABLES | `stock` (units in the bin), `picked` (units taken for orders), `locked` (a Boolean), `pc` (a function from `Pickers` to `"idle"`, `"look"`, `"pick"` or `"unlock"`, one per numbered line) |
| Supplied | `vars`, `Next`, `Spec`, `ShelfEmptied` |
| You write | `TypeOK`, `Init` |
| Actions you write | `Lock(p)`, `Look(p)`, `Pick(p)`, `Unlock(p)`, for a picker `p` |
| Property (`WarehousePickersProps.tla`) | `Safety`, a state predicate |

## What the grader checks

1. Every name in the table exists.
2. Your own `WarehousePickers.cfg` passes, with every action firing and `ShelfEmptied` reached. Leave deadlock checking on: the hidden checks run with it on, so a deadlock fails them even if your cfg hides it.
3. Hidden invariants about units, the lock and the program counter hold on your spec.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: an empty bin, a picker looking again after it emptied, and one picker waiting while the other picks.
6. Your `Safety` holds on the reference spec, and is violated by every hand mutant and every systematic mutant that the reference property catches. A hand mutant that survives is named, with the lesson to revisit.

Run it from the repository root:

```sh
./tla check --gate 06 --twin
```

Hints: `HINTS.md`, under "06-gate-twin hint 1" to "hint 3". A pass with hint 3 open counts as "passed with help".
