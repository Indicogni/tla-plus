\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE RelayPromise -------------------------------
(* The promise the relay makes, with no mechanism in it: "each order event is
   booked once, and then shown as delivered; every event gets there". No
   network, no acks, no dedup table. It counts bookings instead of keeping a
   set of booked events on purpose: with a set, a second booking would map to
   a stutter, and the refinement check could not see it. *)
EXTENDS Naturals

CONSTANTS
    Events  \* as in Relay

VARIABLES
    times,      \* times[e]: how often stock for e has been booked
    delivered   \* events shown as delivered

vars == << times, delivered >>

TypeOK ==
    /\ times \in [Events -> 0..1]
    /\ delivered \subseteq Events

Init ==
    /\ times = [e \in Events |-> 0]
    /\ delivered = {}

Book(e) ==
    /\ times[e] = 0
    /\ times' = [times EXCEPT ![e] = 1]
    /\ UNCHANGED delivered

MarkDelivered(e) ==
    /\ times[e] = 1
    /\ e \notin delivered
    /\ delivered' = delivered \cup {e}
    /\ UNCHANGED times

\* Every event is delivered: the designed end.
Done ==
    /\ delivered = Events
    /\ UNCHANGED vars

Next ==
    \/ \E e \in Events : Book(e)
    \/ \E e \in Events : MarkDelivered(e)
    \/ Done

Liveness ==
    /\ \A e \in Events : WF_vars(Book(e))
    /\ \A e \in Events : WF_vars(MarkDelivered(e))

Spec == Init /\ [][Next]_vars /\ Liveness

\* Witness: every event booked and delivered.
AllDelivered == delivered = Events
==================================================================================
