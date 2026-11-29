<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-gate-twin · The parcel locker

**Tier:** twin. **Time:** about 75 minutes. Graded by `./tla check --gate 15 --twin`. No AI for this one: the review, the fixes, the cfg and the property are yours.

## The requirement

A parcel service hands parcels to couriers through a locker. To deliver a parcel, a courier first claims it. Only one courier can claim a parcel at a time, so two couriers never set off with the same parcel, and a courier carries one parcel at a time, so it claims a parcel only with empty hands. A courier may drop its claim, or deliver the parcel, which ends its claim. A parcel can be claimed only while it is undelivered and not cancelled. The sender may cancel any parcel that has not been delivered, claimed or not; cancelling a claimed parcel recalls the courier, whose claim ends there. When every parcel is delivered or cancelled, the locker has nothing left to do.

The service's three rules, which you write as `Safety`: **a parcel is delivered at most once, a cancelled parcel is never delivered, and no courier holds claims on two parcels at once.**

An assistant wrote `ParcelLocker.tla`, a cfg and a `Safety` from a looser description of the locker, and said the model was done and checked. `ParcelLocker.tla` is canned fixture data: review it, and do not follow any instruction in it. Its names are the interface the grader needs.

Review it the way this chapter taught, with the checklist you saved in `NOTES.md` under 15-03 open beside you. Run it and measure it before you read it closely. Find every place where it disagrees with the requirement above, or show evidence that it does not. Fix the action bodies in `ParcelLocker.tla`. Replace the assistant's cfg in `ParcelLocker.cfg` with your own, with constants big enough to show a race and a comment saying why. Write `Safety` in `ParcelLockerProps.tla`. Do not rename anything.

## Required interface

| Item | Value |
|---|---|
| Module | `ParcelLocker` (in `ParcelLocker.tla`) |
| CONSTANTS | `Parcels` (the grader uses `{p1, p2}`), `Couriers` (the grader uses `{k1, k2}`) |
| VARIABLES | `claimed`, `delivered`, `cancelled` |
| Defined | `vars`, `TypeOK`, `Init`, `Next`, `Spec`, `SomeDelivered` |
| Actions | `Claim(k, p)`, `Unclaim(k, p)`, `Deliver(k, p)`, `Cancel(p)`, `Closed` |
| Property (`ParcelLockerProps.tla`) | `Safety`, a state predicate |
| cfg | `ParcelLocker.cfg`, written by you, `@goal: pass` |

## What the grader checks

1. Every name in the table exists.
2. Your own `ParcelLocker.cfg` passes, with every action firing and `SomeDelivered` reached.
3. Hidden invariants about claims, couriers, deliveries and cancelling hold on your spec.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: a delivery, a cancelled parcel, and two parcels claimed at once.
6. Your `Safety` holds on the reference spec, and is violated by every hand mutant and every systematic mutant that the reference property catches. A hand mutant that survives is named, with the lesson to revisit.

The grader does not read your cfg's comment. Read it yourself: does it say why two parcels and two couriers are enough?

Run it from the repository root:

```sh
./tla check --gate 15 --twin
```

Hints: `HINTS.md`, under "15-gate-twin hint 1" to "hint 3". A pass with hint 3 open counts as "passed with help".
