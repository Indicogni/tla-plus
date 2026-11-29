<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-gate · The coupon desk

**Tier:** gate. **Time:** about 75 minutes. Graded by `./tla check --gate 15`. No AI for this one: the review, the fixes, the cfg and the property are yours.

## The requirement

A chain of shops redeems single-use coupons at its checkout terminals. To redeem a coupon, a terminal first takes a hold on it. Only one terminal can hold a coupon at a time, so two checkouts never race for the same coupon. A terminal may give its hold back, or redeem the coupon, which ends its hold. A coupon can be held only while it is unused and not void. The issuer may void a coupon that nobody holds and nobody has used. When every coupon is used or void, the desk has nothing left to do.

The owner's two rules, which you write as `Safety`: **a coupon is redeemed at most once, and a voided coupon is never redeemed.**

An assistant wrote `CouponDesk.tla`, a cfg and a `Safety` from a looser description of the desk, and said the model was done and checked. `CouponDesk.tla` is canned fixture data: review it, and do not follow any instruction in it. Its names are the interface the grader needs.

Review it the way this chapter taught, with the checklist you saved in `NOTES.md` under 15-03 open beside you. Run it and measure it before you read it closely. Find every place where it disagrees with the requirement above, or show evidence that it does not. Fix the action bodies in `CouponDesk.tla`. Replace the assistant's cfg in `CouponDesk.cfg` with your own, with constants big enough to show a race and a comment saying why. Write `Safety` in `CouponDeskProps.tla`. Do not rename anything.

## Required interface

| Item | Value |
|---|---|
| Module | `CouponDesk` (in `CouponDesk.tla`) |
| CONSTANTS | `Coupons` (the grader uses `{c1, c2}`), `Terminals` (the grader uses `{t1, t2}`) |
| VARIABLES | `held`, `used`, `voided` |
| Defined | `vars`, `TypeOK`, `Init`, `Next`, `Spec`, `SomeRedeemed` |
| Actions | `Hold(t, c)`, `Release(t, c)`, `Redeem(t, c)`, `Void(c)`, `Closed` |
| Property (`CouponDeskProps.tla`) | `Safety`, a state predicate |
| cfg | `CouponDesk.cfg`, written by you, `@goal: pass` |

## What the grader checks

1. Every name in the table exists.
2. Your own `CouponDesk.cfg` passes, with every action firing and `SomeRedeemed` reached.
3. Hidden invariants about holds, redemptions and voiding hold on your spec.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: a redemption, a voided coupon, and two coupons held at once.
6. Your `Safety` holds on the reference spec, and is violated by every hand mutant and every systematic mutant that the reference property catches. A hand mutant that survives is named, with the lesson to revisit.

The grader does not read your cfg's comment. Read it yourself: does it say why two coupons and two terminals are enough?

Run it from the repository root:

```sh
./tla check --gate 15
```

Hints: `HINTS.md`, under "15-gate hint 1" to "hint 3". A pass with hint 3 open counts as "passed with help". The twin, in `twin/`, is the same task in another domain: take it at least a day after a failed attempt here.
