<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05-gate · Meeting rooms

**Tier:** gate. **Time:** about 75 minutes. Graded by `./tla check --gate 05`. No AI for this one: write the spec and the property yourself.

## The requirement

An office books its meeting rooms by time slot. Every room has a calendar showing who has it in each slot of the day, or that it is free. Every person also keeps their own calendar: the set of room-and-slot bookings they hold. At the start of the day every room is free and nobody holds anything.

A person may book a room in a slot when the room is free in that slot, they have no other booking in that slot, and they hold fewer than `Quota` bookings. Booking updates both the room's calendar and the person's. A person may cancel a booking they hold, which frees the room and removes it from their calendar. Nobody can cancel someone else's booking.

The facilities manager's requirements, which you write together as `Safety`: **the room calendars and the personal calendars always agree; nobody is in two rooms at the same time; nobody holds more than `Quota` bookings.** Turning those sentences into formulas over the two variables is your job.

The skeleton gives you the constants, the variables, `vars`, `Next`, `Spec`, the action names with their parameters, and the witness `QuotaUsed`. You write `TypeOK`, `Init`, `Book`, `Cancel` and `Safety`. Do not rename anything.

## Required interface

| Item | Value |
|---|---|
| Module | `MeetingRooms` (in `MeetingRooms.tla`) |
| CONSTANTS | `Rooms` (the grader uses `{oak, elm}`), `Slots` (`{early, midday, late}`), `People` (`{p1, p2}`), `Nobody` (a model value), `Quota` (2) |
| VARIABLES | `cal`, a function of a room and a slot; `held`, a function of a person |
| Supplied | `vars`, `Next`, `Spec`, `QuotaUsed` |
| You write | `TypeOK`, `Init`, `Book(p, r, t)`, `Cancel(p, r, t)` |
| Property (`MeetingRoomsProps.tla`) | `Safety`, a state predicate |

`cal[r, t]` is who has room `r` in slot `t`, or `Nobody`. `held[p]` is the set of `<<r, t>>` pairs that person `p` has booked.

A function of a room and a slot is a function whose domain is a set of pairs, `Rooms \X Slots`: `cal[r, t]` means `cal[<<r, t>>]`, and `x[2]` is the second part of a pair `x`. The notation for building and updating one is in 05-02 (IN YOUR EDITOR), and the 05-02 Core uses it.

## What the grader checks

1. Every name in the table exists.
2. Your own `MeetingRooms.cfg` passes, with every action firing and `QuotaUsed` reached.
3. Hidden invariants about the shape of both calendars, their agreement, clashes and the quota hold on your spec.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: a person at their quota, a room booked all day, and two different people in two rooms in the same slot.
6. Your `Safety` holds on the reference spec, and is violated by every hand mutant and every systematic mutant that the reference property catches. A hand mutant that survives is named, with the lesson to revisit.

The grader does not check who cancels, except through the calendars: a `Cancel` that lets anyone free a room shows up only because the two calendars stop agreeing.

Run it from the repository root:

```sh
./tla check --gate 05
```

Hints: `HINTS.md`, under "05-gate hint 1" to "hint 3". A pass with hint 3 open counts as "passed with help". The twin, in `twin/`, is the same task in another domain: take it at least a day after a failed attempt here.
