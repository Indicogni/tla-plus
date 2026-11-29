\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE LoyaltyFifo -----------------------------
(* Evidence for question 3 of trace task 2. The same loyalty service, with
   its last-id check, behind a FIFO channel that keeps messages in order
   and may deliver the message at its head twice in a row. Abstracted away:
   everything else, as in LoyaltyPoints. *)
EXTENDS Naturals, Sequences

CONSTANTS
    Purchases,  \* the cfg uses {u1, u2}, as for LoyaltyPoints
    NoId        \* a model value: the service has handled nothing yet

VARIABLES
    chan,       \* the channel: purchase ids in the order they were sent
    reported,   \* the purchases the tills have reported
    lastId,     \* the purchase id of the last message the service handled
    stamps      \* the ledger: the purchase id of every stamp awarded

vars == << chan, reported, lastId, stamps >>

TypeOK ==
    /\ chan \in Seq(Purchases)
    /\ reported \subseteq Purchases
    /\ lastId \in Purchases \cup {NoId}
    /\ stamps \in Seq(Purchases)

Init ==
    /\ chan = << >>
    /\ reported = {}
    /\ lastId = NoId
    /\ stamps = << >>

Report(u) ==
    /\ u \notin reported
    /\ reported' = reported \cup {u}
    /\ chan' = Append(chan, u)
    /\ UNCHANGED << lastId, stamps >>

\* The service handles the message at the head: a stamp unless it repeats
\* the last id. The message leaves the channel.
Award ==
    /\ chan # << >>
    /\ stamps' = IF Head(chan) # lastId THEN Append(stamps, Head(chan)) ELSE stamps
    /\ lastId' = Head(chan)
    /\ chan' = Tail(chan)
    /\ UNCHANGED reported

\* The channel delivers its head without dropping it, so it arrives again
\* next: a duplicate, but in order.
AwardKeep ==
    /\ chan # << >>
    /\ Head(chan) # lastId
    /\ stamps' = Append(stamps, Head(chan))
    /\ lastId' = Head(chan)
    /\ UNCHANGED << chan, reported >>

Next ==
    \/ \E u \in Purchases : Report(u)
    \/ Award
    \/ AwardKeep

Spec == Init /\ [][Next]_vars

OneStampPerPurchase ==
    \A i, j \in 1..Len(stamps) : i # j => stamps[i] # stamps[j]

\* Witness: a duplicate is about to be delivered, after another purchase
\* was reported.
DuplicateNext == chan # << >> /\ Head(chan) = lastId /\ reported = Purchases
=============================================================================
