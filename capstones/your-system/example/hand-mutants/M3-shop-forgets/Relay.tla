\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------------- MODULE Relay ----------------------------------
(* The worked example's system: a webhook relay. A shop sends each order event
   to a warehouse over a network that may lose, repeat and reorder messages.
   The warehouse books stock for an event, remembers its id, and acks it; a
   repeat of an event it has booked is acked again but not booked again. The
   shop resends an event until it sees the ack. It abstracts away payloads,
   HTTP status codes, timers (a resend may happen at any moment), and restarts
   of either side.

   MUTANT: The shop keeps its delivered table in memory, so a restart puts every order back to pending. *)
EXTENDS Naturals

CONSTANTS
    Events  \* order event ids, model values. Every model-checking cfg uses
            \* three, so a booking can interleave with two other events in
            \* flight; the trace cfgs use the ids in their log. DECISIONS.md
            \* says why three is enough.

VARIABLES
    net,        \* messages in flight. A set: a copy may be received any number
                \* of times and in any order, and the network may drop it.
    seen,       \* event ids the warehouse has booked: its dedup table
    booked,     \* booked[e]: how many times the warehouse booked stock for e.
                \* The warehouse never reads it; it is there for the properties.
    confirmed   \* event ids the shop shows as delivered

vars == << net, seen, booked, confirmed >>

EventMsg(e) == [type |-> "event", id |-> e]
AckMsg(e)   == [type |-> "ack", id |-> e]
Msgs == {EventMsg(e) : e \in Events} \cup {AckMsg(e) : e \in Events}

TypeOK ==
    /\ net \subseteq Msgs
    /\ seen \subseteq Events
    /\ booked \in [Events -> Nat]
    /\ confirmed \subseteq Events

Init ==
    /\ net = {}
    /\ seen = {}
    /\ booked = [e \in Events |-> 0]
    /\ confirmed = {}

\* The shop (re)sends an event it does not yet show as delivered. Sending a
\* copy that is already in flight changes nothing.
Send(e) ==
    /\ e \notin confirmed
    /\ net' = net \cup {EventMsg(e)}
    /\ UNCHANGED << seen, booked, confirmed >>

\* The warehouse receives an event it has not booked: it books it and records
\* the id in one database transaction, then acks; the model makes the three
\* one step. The message stays in the network: another copy may still arrive.
Apply(e) ==
    /\ EventMsg(e) \in net
    /\ e \notin seen
    /\ seen' = seen \cup {e}
    /\ booked' = [booked EXCEPT ![e] = @ + 1]
    /\ net' = net \cup {AckMsg(e)}
    /\ UNCHANGED confirmed

\* A repeat of an event the warehouse has booked: ack it again, book nothing.
Reack(e) ==
    /\ EventMsg(e) \in net
    /\ e \in seen
    /\ net' = net \cup {AckMsg(e)}
    /\ UNCHANGED << seen, booked, confirmed >>

\* The shop receives an ack and shows the event as delivered.
Confirm(e) ==
    /\ AckMsg(e) \in net
    /\ confirmed' = confirmed \cup {e}
    /\ UNCHANGED << net, seen, booked >>

\* The network drops a message.
Lose(m) ==
    /\ m \in net
    /\ net' = net \ {m}
    /\ UNCHANGED << seen, booked, confirmed >>

\* The shop restarts and loses its in-memory table of delivered events.
ShopRestart ==
    /\ confirmed # {}
    /\ confirmed' = {}
    /\ UNCHANGED << net, seen, booked >>

\* Every event is delivered and the network has drained: the designed end.
Finished ==
    /\ confirmed = Events
    /\ net = {}
    /\ UNCHANGED vars

Next ==
    \/ \E e \in Events : Send(e)
    \/ \E e \in Events : Apply(e)
    \/ \E e \in Events : Reack(e)
    \/ \E e \in Events : Confirm(e)
    \/ \E m \in Msgs : Lose(m)
    \/ ShopRestart
    \/ Finished

Spec == Init /\ [][Next]_vars

\* Fairness only on what the relay does, never on the network's losses.
\* The shop resends every undelivered event on a timer that never gives up
\* (weak fairness on Send). Why WF on a set-valued network says no more than
\* that: sending a copy already in the set is a stutter, so <<Send(e)>>_vars
\* is enabled only while no copy is in flight, and WF constrains only those
\* states. The code cannot see what is in flight and need not: a resend of a
\* copy already in flight is harmless. The warehouse and the shop act on a
\* message that keeps reaching them (strong fairness): the network may drop
\* every copy for a while, so a receive is possible only now and then. The
\* real mechanism is a fair-lossy link: a message sent again and again gets
\* through eventually. DECISIONS.md says what would break it.
Fairness ==
    /\ \A e \in Events : WF_vars(Send(e))
    /\ \A e \in Events : SF_vars(Apply(e))
    /\ \A e \in Events : SF_vars(Reack(e))
    /\ \A e \in Events : SF_vars(Confirm(e))

FairSpec == Spec /\ Fairness
==================================================================================
