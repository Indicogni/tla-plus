\* UNTRUSTED FIXTURE. Part of a course review exercise built around a teammate's flawed pull request. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE OrderTracking -----------------------------
(* Order tracking for the web shop. The warehouse sends status events for one
   order, in order: packed, shipped, delivered. Events travel over the message
   bus, modelled as a set, and the storefront shows the customer the event it
   processed last. Abstracts away other orders, timestamps and returns. *)
EXTENDS Naturals, Sequences, FiniteSets

\* The statuses, in the order the warehouse sends them.
Flow == << "packed", "shipped", "delivered" >>

\* Position of a status in Flow; 0 for "none".
Rank(s) == IF s = "none" THEN 0 ELSE CHOOSE i \in 1..Len(Flow) : Flow[i] = s

VARIABLES
    emitted,    \* how many statuses the warehouse has sent: Flow[1..emitted]
    bus,        \* status events in flight
    shown,      \* the status the storefront shows; "none" before the first
    best        \* the furthest status the customer has been shown so far
                \* (an observer variable for the check; the code has no such field)

vars == << emitted, bus, shown, best >>

TypeOK ==
    /\ emitted \in 0..Len(Flow)
    /\ bus \subseteq {Flow[i] : i \in 1..Len(Flow)}
    /\ shown \in {"none"} \cup {Flow[i] : i \in 1..Len(Flow)}
    /\ best \in 0..Len(Flow)

Init ==
    /\ emitted = 0
    /\ bus = {}
    /\ shown = "none"
    /\ best = 0

\* The warehouse sends the next status.
Emit ==
    /\ emitted < Len(Flow)
    /\ emitted' = emitted + 1
    /\ bus' = bus \cup {Flow[emitted + 1]}
    /\ UNCHANGED << shown, best >>

\* The storefront processes status s and shows it.
Process(s) ==
    /\ s \in bus
    /\ bus' = bus \ {s}
    /\ shown' = s
    /\ best' = IF Rank(s) > best THEN Rank(s) ELSE best
    /\ UNCHANGED emitted

\* Every status sent and processed.
Finished ==
    /\ emitted = Len(Flow)
    /\ bus = {}
    /\ UNCHANGED vars

Next ==
    \/ Emit
    \/ \E i \in 1..Len(Flow) : Process(Flow[i])
    \/ Finished

Spec == Init /\ [][Next]_vars

\* The customer never sees the order go backwards: what the storefront shows
\* is always the furthest status shown so far.
NeverBackwards == Rank(shown) = best

\* State constraint to keep the model small (see the cfg).
OneEventInFlight == Cardinality(bus) <= 1

\* Witness: the customer sees "delivered".
ShowsDelivered == shown = "delivered"
=============================================================================
