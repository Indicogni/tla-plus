<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 06-gate · The box office

**Tier:** gate. **Time:** about 60 minutes. Graded by `./tla check --gate 06`. No AI for this one: write the spec and the property yourself.

## The requirement

A small theatre sells tickets for one show from two windows. Each window has a seller, and both sellers draw on one shared pool of `Tickets` tickets. The pool has a lock, a single flag that one seller at a time can hold.

Each seller repeats the same routine for every customer, one line at a time:

1. Wait until the lock is free, then take it.
2. Look at the pool. If a ticket is left, go on to sell it; if not, skip the sale.
3. Sell: take one ticket out of the pool and hand it to the customer.
4. Give the lock back, and start again with the next customer.

Every numbered line is its own step: the other seller can act between any two of them. Write the routine with a program counter by hand. The sellers never stop: after the show sells out, they keep turning customers away.

The owner's one requirement, which you write as `Safety`: **the box office never sells a ticket the show does not have.** Turning that sentence into a formula over the variables is your job.

The skeleton gives you the variables, `vars`, `Next`, `Spec`, the witness `SoldOut`, and the action names. You write `TypeOK`, `Init`, the four actions in `TicketSellers.tla`, and `Safety` in `TicketSellersProps.tla`. Do not rename anything.

## Required interface

| Item | Value |
|---|---|
| Module | `TicketSellers` (in `TicketSellers.tla`) |
| CONSTANTS | `Sellers` (the grader uses `{s1, s2}`), `Tickets` (your cfg uses 2; the hidden checks use 3, so write `Tickets`, never its value) |
| VARIABLES | `left` (tickets in the pool), `sold` (tickets handed out), `locked` (a Boolean), `pc` (a function from `Sellers` to `"idle"`, `"check"`, `"sell"` or `"release"`, one per numbered line) |
| Supplied | `vars`, `Next`, `Spec`, `SoldOut` |
| You write | `TypeOK`, `Init` |
| Actions you write | `Acquire(s)`, `Check(s)`, `Sell(s)`, `Release(s)`, for a seller `s` |
| Property (`TicketSellersProps.tla`) | `Safety`, a state predicate |

## What the grader checks

1. Every name in the table exists.
2. Your own `TicketSellers.cfg` passes, with every action firing and `SoldOut` reached. Leave deadlock checking on: the hidden checks run with it on, so a deadlock fails them even if your cfg hides it.
3. Hidden invariants about tickets, the lock and the program counter hold on your spec.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: a sold-out show, a seller checking again after the sell-out, and one seller waiting while the other sells.
6. Your `Safety` holds on the reference spec, and is violated by every hand mutant and every systematic mutant that the reference property catches. A hand mutant that survives is named, with the lesson to revisit.

Run it from the repository root:

```sh
./tla check --gate 06
```

Hints: `HINTS.md`, under "06-gate hint 1" to "hint 3". A pass with hint 3 open counts as "passed with help". The twin, in `twin/`, is the same task in another domain: take it at least a day after a failed attempt here.
