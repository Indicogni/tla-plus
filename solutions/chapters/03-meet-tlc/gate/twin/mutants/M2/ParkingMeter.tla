\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE ParkingMeter -----------------------------
(* A pay-and-display parking meter. Drivers feed coins toward one fixed fee,
   may cancel and get their coins back, and get a printed ticket once they
   have paid in full. It abstracts away coin values, time on the ticket,
   cards, and paper jams. *)
EXTENDS Naturals

CONSTANTS
    Fee,    \* coins per ticket; the grader uses 2, so a cancel can return a
            \* partial payment and a one-coin shortcut is visible
    Paper   \* tickets the roll can print; the grader uses 2, so the roll can
            \* run out and the second ticket can differ from the first

VARIABLES
    paid,     \* coins fed toward the current ticket
    cashbox,  \* coins kept in the cash box
    tickets,  \* tickets printed so far
    paper     \* tickets left on the roll

vars == << paid, cashbox, tickets, paper >>

TypeOK ==
    /\ paid \in 0..Fee
    /\ cashbox \in 0..(Fee * Paper)
    /\ tickets \in 0..Paper
    /\ paper \in 0..Paper

Init ==
    /\ paid = 0
    /\ cashbox = 0
    /\ tickets = 0
    /\ paper = Paper

\* >>> GAP g1 (gate): a driver feeds one coin, while the payment is below Fee. Coins are accepted even when the roll is empty.
FeedCoin ==
    /\ paid < Fee
    /\ paid' = paid + 1
    /\ UNCHANGED << cashbox, tickets, paper >>
\* <<< GAP g1

\* >>> GAP g2 (gate): the driver gets every coin of the payment back. Nothing else changes.
Cancel ==
    /\ paid > 0
    /\ paid' = 0
    /\ paper > 0
    /\ paper' = paper - 1
    /\ tickets' = tickets + 1
    /\ UNCHANGED cashbox
\* <<< GAP g2

\* >>> GAP g3 (gate): with Fee coins paid and paper left, one ticket prints and the payment moves into the cash box.
PrintTicket ==
    /\ paid = Fee
    /\ paper > 0
    /\ paper' = paper - 1
    /\ tickets' = tickets + 1
    /\ cashbox' = cashbox + paid
    /\ paid' = 0
\* <<< GAP g3

Next ==
    \/ FeedCoin
    \/ Cancel
    \/ PrintTicket

Spec == Init /\ [][Next]_vars

\* The witness your cfg must reach: at least one ticket was printed.
TicketIssued == tickets > 0
=============================================================================
