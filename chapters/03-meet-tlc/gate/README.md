<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 03-gate · The coin box

**Tier:** gate. **Time:** about 60 minutes. Graded by `./tla check --gate 03`. No AI for this one: write the actions and the property yourself.

## The requirement

A snack machine sells one kind of item at a fixed price of `Price` coins. It starts with `Stock` items and an empty coin box.

A customer inserts coins one at a time. The machine holds them as credit until the credit reaches `Price`; it accepts no more coins than that. A customer may ask for a refund at any time while there is credit, and gets every coin of the credit back. Coins are accepted even when the machine has sold out; a customer who did not notice gets them back with a refund.

When the credit equals `Price` and an item is in stock, the machine drops one item and moves the credit into the coin box. Nothing else ever moves coins into or out of the box.

The owner's one requirement, which you write as `Safety`: **no item leaves the machine unpaid.** Turning that sentence into a formula over the four variables is your job.

The skeleton gives you the variables, `TypeOK`, `Init`, the witness `CompletedSale`, and the three action names. Fill in the three action bodies in `VendingMachine.tla` and `Safety` in `VendingMachineProps.tla`. Do not rename anything.

## Required interface

| Item | Value |
|---|---|
| Module | `VendingMachine` (in `VendingMachine.tla`) |
| CONSTANTS | `Price` (the grader uses 2), `Stock` (the grader uses 2) |
| VARIABLES | `credit`, `box`, `sales`, `stock` |
| Supplied | `vars`, `TypeOK`, `Init`, `Next`, `Spec`, `CompletedSale` |
| Actions you write | `InsertCoin`, `Refund`, `Dispense` (no parameters) |
| Property (`VendingMachineProps.tla`) | `Safety`, a state predicate |

## What the grader checks

1. Every name in the table exists.
2. Your own `VendingMachine.cfg` passes, with every action firing and `CompletedSale` reached.
3. Hidden invariants about payment, stock and credit hold on your spec.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: a sale, a sold-out machine, and a partial payment that could be refunded.
6. Your `Safety` holds on the reference spec, and is violated by every hand mutant and every systematic mutant that the reference property catches. A hand mutant that survives is named, with the lesson to revisit.

The grader does not check three things; read your answer against the requirement for each yourself:

- that a refund returns every coin of the credit, rather than some of it;
- that `Dispense` empties the credit (a `Dispense` that leaves it in place reaches the same states as the reference, so no state invariant can tell them apart);
- that `Safety` uses `Price` rather than the number the grader gives it.

Run it from the repository root:

```sh
./tla check --gate 03
```

Hints: `HINTS.md`, under "03-gate hint 1" to "hint 3". A pass with hint 3 open counts as "passed with help". The twin, in `twin/`, is the same task in another domain: take it at least a day after a failed attempt here.
