<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05-gate-twin · Library loans

**Tier:** twin. **Time:** about 75 minutes. Graded by `./tla check --gate 05 --twin`. No AI for this one: write the spec and the property yourself.

## The requirement

A small library holds a few titles, and each title has the same copy labels. The shelf record shows, for every copy of every title, which member has it, or that it is on the shelf. Every member also has a card listing the copies they have borrowed. At opening time every copy is on the shelf and every card is empty.

A member may borrow a copy of a title when that copy is on the shelf, they do not already have a copy of that title, and they hold fewer than `Limit` loans. Borrowing updates both the shelf record and the member's card. A member may return a copy they have borrowed, which puts it back on the shelf and removes it from their card. Nobody can return a copy for someone else.

The librarian's requirements, which you write together as `Safety`: **the shelf record and the members' cards always agree; nobody holds two copies of the same title; nobody holds more than `Limit` loans.** Turning those sentences into formulas over the two variables is your job.

The skeleton gives you the constants, the variables, `vars`, `Next`, `Spec`, the action names with their parameters, and the witness `LimitReached`. You write `TypeOK`, `Init`, `Borrow`, `Return` and `Safety`. Do not rename anything.

## Required interface

| Item | Value |
|---|---|
| Module | `LibraryLoans` (in `LibraryLoans.tla`) |
| CONSTANTS | `Copies` (the grader uses `{copyA, copyB}`), `Titles` (`{atlas, novel, poems}`), `Members` (`{m1, m2}`), `OnShelf` (a model value), `Limit` (2) |
| VARIABLES | `shelf`, a function of a copy and a title; `loans`, a function of a member |
| Supplied | `vars`, `Next`, `Spec`, `LimitReached` |
| You write | `TypeOK`, `Init`, `Borrow(m, c, t)`, `Return(m, c, t)` |
| Property (`LibraryLoansProps.tla`) | `Safety`, a state predicate |

`shelf[c, t]` is the member holding copy `c` of title `t`, or `OnShelf`. `loans[m]` is the set of `<<c, t>>` pairs that member `m` has borrowed.

A function of a copy and a title is a function whose domain is a set of pairs, `Copies \X Titles`: `shelf[c, t]` means `shelf[<<c, t>>]`, and `x[2]` is the second part of a pair `x`. The notation for building and updating one is in 05-02 (IN YOUR EDITOR), and the 05-02 Core uses it.

## What the grader checks

1. Every name in the table exists.
2. Your own `LibraryLoans.cfg` passes, with every action firing and `LimitReached` reached.
3. Hidden invariants about the shape of both records, their agreement, duplicate titles and the limit hold on your spec.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: a member at the limit, every title with a copy out, and both copies of one title out at once.
6. Your `Safety` holds on the reference spec, and is violated by every hand mutant and every systematic mutant that the reference property catches. A hand mutant that survives is named, with the lesson to revisit.

The grader does not check who returns a copy, except through the records: a `Return` that lets anyone shelve a copy shows up only because the shelf and the cards stop agreeing.

Run it from the repository root:

```sh
./tla check --gate 05 --twin
```

Hints: `HINTS.md`, under "05-gate-twin hint 1" to "hint 3". A pass with hint 3 open counts as "passed with help".
