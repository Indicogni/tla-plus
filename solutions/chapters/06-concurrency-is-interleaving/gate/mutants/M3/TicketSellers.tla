\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE TicketSellers ----------------------------
(* Two box-office sellers share one pool of tickets for a show. A seller
   takes the pool's lock, checks whether a ticket is left, sells one if so,
   and gives the lock back; then serves the next customer. Each line of the
   sellers' code is one step, with a program counter written by hand.
   Abstracted away: seat numbers, prices, payment, refunds and customers. *)
EXTENDS Naturals

CONSTANTS
    Sellers,  \* the sellers; the grader uses {s1, s2}, the fewest that race
    Tickets   \* tickets for the show; your cfg uses 2, so the last ticket
              \* can be fought over after one has gone (hidden checks use 3)

VARIABLES
    left,    \* tickets still in the pool
    sold,    \* tickets handed to customers so far
    locked,  \* TRUE while some seller holds the pool's lock
    pc       \* pc[s]: "idle", "check", "sell" or "release"

vars == << left, sold, locked, pc >>

\* >>> GAP g1 (gate): what kind of value each variable holds.
TypeOK ==
    /\ left \in 0..Tickets
    /\ sold \in 0..Tickets
    /\ locked \in BOOLEAN
    /\ pc \in [Sellers -> {"idle", "check", "sell", "release"}]
\* <<< GAP g1

\* >>> GAP g2 (gate): every ticket in the pool, none sold, the lock free, every seller idle.
Init ==
    /\ left = Tickets
    /\ sold = 0
    /\ locked = FALSE
    /\ pc = [s \in Sellers |-> "idle"]
\* <<< GAP g2

\* >>> GAP g3 (gate): an idle seller takes the lock, if it is free, and goes on to "check".
Acquire(s) ==
    /\ pc[s] = "idle"
    /\ ~locked
    /\ locked' = TRUE
    /\ pc' = [pc EXCEPT ![s] = "check"]
    /\ UNCHANGED << left, sold >>
\* <<< GAP g3

\* >>> GAP g4 (gate): holding the lock, look at the pool: a ticket left means "sell", none means "release".
Check(s) ==
    /\ pc[s] = "check"
    /\ pc' = [pc EXCEPT ![s] = IF left > 0 THEN "sell" ELSE "release"]
    /\ locked' = FALSE
    /\ UNCHANGED << left, sold >>
\* <<< GAP g4

\* >>> GAP g5 (gate): take one ticket out of the pool and hand it to the customer; then "release".
Sell(s) ==
    /\ pc[s] = "sell"
    /\ left' = left - 1
    /\ sold' = sold + 1
    /\ pc' = [pc EXCEPT ![s] = "release"]
    /\ UNCHANGED locked
\* <<< GAP g5

\* >>> GAP g6 (gate): give the lock back and go back to "idle" for the next customer.
Release(s) ==
    /\ pc[s] = "release"
    /\ locked' = FALSE
    /\ pc' = [pc EXCEPT ![s] = "idle"]
    /\ UNCHANGED << left, sold >>
\* <<< GAP g6

Next ==
    \E s \in Sellers :
        \/ Acquire(s)
        \/ Check(s)
        \/ Sell(s)
        \/ Release(s)

Spec == Init /\ [][Next]_vars

\* The witness your cfg must reach: every ticket has been sold.
SoldOut == sold = Tickets
=============================================================================
