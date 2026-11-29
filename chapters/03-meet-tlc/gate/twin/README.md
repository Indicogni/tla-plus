<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 03-gate-twin · The parking meter

**Tier:** twin. **Time:** about 60 minutes. Graded by `./tla check --gate 03 --twin`. No AI for this one: write the actions and the property yourself.

## The requirement

A pay-and-display parking meter sells one kind of ticket at a fixed fee of `Fee` coins. Its roll can print `Paper` tickets, and its cash box starts empty.

A driver feeds coins one at a time. The meter holds them as a payment until the payment reaches `Fee`; it accepts no more coins than that. A driver may cancel at any time while there is a payment, and gets every coin of it back. Coins are accepted even when the roll is empty; a driver who did not notice gets them back by cancelling.

When the payment equals `Fee` and paper is left, the meter prints one ticket and moves the payment into the cash box. Nothing else ever moves coins into or out of the cash box.

The council's one requirement, which you write as `Safety`: **no ticket prints unpaid.** Turning that sentence into a formula over the four variables is your job.

The skeleton gives you the variables, `TypeOK`, `Init`, the witness `TicketIssued`, and the three action names. Fill in the three action bodies in `ParkingMeter.tla` and `Safety` in `ParkingMeterProps.tla`. Do not rename anything.

## Required interface

| Item | Value |
|---|---|
| Module | `ParkingMeter` (in `ParkingMeter.tla`) |
| CONSTANTS | `Fee` (the grader uses 2), `Paper` (the grader uses 2) |
| VARIABLES | `paid`, `cashbox`, `tickets`, `paper` |
| Supplied | `vars`, `TypeOK`, `Init`, `Next`, `Spec`, `TicketIssued` |
| Actions you write | `FeedCoin`, `Cancel`, `PrintTicket` (no parameters) |
| Property (`ParkingMeterProps.tla`) | `Safety`, a state predicate |

## What the grader checks

1. Every name in the table exists.
2. Your own `ParkingMeter.cfg` passes, with every action firing and `TicketIssued` reached.
3. Hidden checks hold on your spec: invariants about payment, paper and the cash box; a step check that every coin moves as the requirement says (a cancel returns the whole payment, and `PrintTicket` empties it); a check that a coin is accepted whenever the payment is below `Fee` and a cancel is possible whenever there is a payment; and a check that your `Safety` gives the same verdicts when `Fee` changes, so it uses `Fee` and not the number the cfg gives it.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: a ticket, an empty roll, and a partial payment.
6. Your `Safety` holds on the reference spec, and is violated by every hand mutant and every systematic mutant that the reference property catches. A hand mutant that survives is named, with the lesson to revisit.

Run it from the repository root:

```sh
./tla check --gate 03 --twin
```

Hints: `HINTS.md`, under "03-gate-twin hint 1" to "hint 3". A pass with hint 3 open counts as "passed with help".
