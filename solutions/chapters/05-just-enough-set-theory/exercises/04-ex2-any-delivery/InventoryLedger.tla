\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE InventoryLedger ---------------------------
(* The teammate's storeroom from lesson 05-04, with the ledger and a record
   of each delivery. A driver offers between 1 and MaxDelivery units at
   once; shipping takes one unit. The storeroom's new rule: when an offer
   does not all fit, take what fits and the driver carries the rest back.
   The ledger's running total must match the shelves, and no bin may ever
   hold more than Cap. It abstracts away item kinds, prices, and who does
   the counting. *)
EXTENDS Naturals

CONSTANTS
    Bins,        \* the bins; the cfg uses the model values left and right
    Cap,         \* units one bin holds; the cfg uses 3
    MaxDelivery  \* the largest offer; the cfg uses 2, so an offer can be
                 \* bigger than the room left in a bin

VARIABLES
    qty,         \* qty[b] is the number of units in bin b
    ledger,      \* the ledger's running total of units in the storeroom
    last,        \* the size of the most recent offer, 0 before any
    back         \* units the driver carried back on the most recent
                 \* delivery, 0 before any

vars == << qty, ledger, last, back >>

TypeOK ==
    /\ qty \in [Bins -> Nat]
    /\ ledger \in Nat
    /\ last \in 0..MaxDelivery
    /\ back \in 0..MaxDelivery

\* The units on the shelves of the bins in S. CHOOSE is safe here: any bin
\* gives the same sum.
RECURSIVE Total(_)
Total(S) ==
    IF S = {} THEN 0
    ELSE LET b == CHOOSE x \in S : TRUE
         IN  qty[b] + Total(S \ {b})

Init ==
    /\ qty = [b \in Bins |-> 0]
    /\ ledger = 0
    /\ last = 0
    /\ back = 0

\* >>> GAP g1 (core): change Deliver so that any offer from 1 to MaxDelivery can arrive, and the bin takes only what fits.
\* An offer of n units at bin b, for every n the driver may bring. The bin
\* needs room for at least one unit; it takes what fits, and the rest goes back.
Deliver(b) ==
    \E n \in 1..MaxDelivery :
        LET fits == IF qty[b] + n <= Cap THEN n ELSE Cap - qty[b]
        IN  /\ qty[b] < Cap
            /\ qty' = [qty EXCEPT ![b] = @ + fits]
            /\ ledger' = ledger + fits
            /\ last' = n
            /\ back' = n - fits
\* <<< GAP g1

Ship(b) ==
    /\ qty[b] > 0
    /\ qty' = [qty EXCEPT ![b] = @ - 1]
    /\ ledger' = ledger - 1
    /\ UNCHANGED << last, back >>

Next ==
    \/ \E b \in Bins : Deliver(b)
    \/ \E b \in Bins : Ship(b)

Spec == Init /\ [][Next]_vars

\* The requirements: no bin over capacity, the books match the shelves, and
\* every delivery puts at least one unit on the shelf, so the driver never
\* carries back a whole offer (a full bin is not offered one).
WithinCapacity == \A b \in Bins : qty[b] <= Cap
LedgerMatches == ledger = Total(Bins)
NeverAllBack == last = 0 \/ back < last
\* An offer is at least one unit, so last reads 0 only before the first
\* delivery: no step sets it back to 0.
NoEmptyOffer == [][last' = 0 => last = 0]_vars

\* Witness: an offer of a single unit.
SmallDelivery == last = 1

\* Claims we want TLC to refute. No offer is ever MaxDelivery units: a
\* storeroom that takes real deliveries must break it. The driver never
\* carries anything back: a storeroom that takes what fits must break it.
NoFullDelivery == last # MaxDelivery
NothingCarriedBack == back = 0
=============================================================================
