\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE PaidWebhook ------------------------------
(* A shop learns that an order is paid from a payment provider's webhook. The
   provider sends a "paid" event and retries until the shop acknowledges it;
   the network may lose the event or the acknowledgement, so the shop can
   receive the same event twice. The shop credits the order and records the
   event id in its dedup table in one database transaction. It abstracts away
   amounts, signatures, status codes, retry timing and every other event. *)
EXTENDS Naturals

CONSTANT
    Orders  \* the orders that get paid; the cfg uses two model values, the
            \* smallest set in which a dedup table keyed by the wrong thing
            \* can mistake one order for another

VARIABLES
    paid,     \* orders the customer has paid, as the provider records it
    hooks,    \* orders whose "paid" event is in flight to the shop
    acks,     \* orders whose acknowledgement is in flight to the provider
    acked,    \* orders the provider has seen acknowledged: it stops retrying
    seen,     \* the shop's dedup table: event ids it has handled
    credits   \* credits[o]: how many times the shop's ledger credited order o

vars == << paid, hooks, acks, acked, seen, credits >>

\* >>> GAP g1 (capstone): every variable but credits is a set of orders; credits maps each order to a natural number.
TypeOK == TRUE                               \* GAP
\* <<< GAP g1

\* >>> GAP g2 (capstone): nothing is paid, nothing is in flight, the dedup table is empty and no order has a credit.
Init ==
    /\ paid = {}
    /\ hooks = {}
    /\ acks = {}
    /\ acked = {}
    /\ seen = {}                                 \* GAP
\* <<< GAP g2

\* >>> GAP g3 (capstone): the customer pays order o once; the provider sends the first event.
Pay(o) == FALSE                              \* GAP
\* <<< GAP g3

\* >>> GAP g4 (capstone): the provider's retry timer fires for a paid order it has not seen acknowledged.
Retry(o) == FALSE                            \* GAP
\* <<< GAP g4

\* >>> GAP g5 (capstone): the shop handles one delivery in one transaction: take the event off the network, credit unless the id is in the dedup table, record the id, acknowledge.
Handle(o) == FALSE                           \* GAP
\* <<< GAP g5

\* >>> GAP g6 (capstone): the network loses an event in flight.
LoseHook(o) == FALSE                         \* GAP
\* <<< GAP g6

\* >>> GAP g7 (capstone): the network loses an acknowledgement in flight.
LoseAck(o) == FALSE                          \* GAP
\* <<< GAP g7

\* >>> GAP g8 (capstone): an acknowledgement arrives; the provider stops retrying that order.
GetAck(o) == FALSE                           \* GAP
\* <<< GAP g8

\* Settled is a disjunct of Next that is enabled only when the run is over.
\* Its step changes nothing, so it adds no behaviors: [][Next]_vars allows a
\* step that changes nothing at any time anyway. Its only effect is to give
\* the end state a successor, so TLC's deadlock check does not report a
\* finished run. Deadlock checking can then stay on, and a deadlock report
\* means an order really is stuck.
\* >>> GAP g9 (capstone): the run is over: every order paid and acknowledged, nothing in flight. The step changes nothing.
Settled == FALSE                             \* GAP
\* <<< GAP g9

Next ==
    \/ \E o \in Orders : Pay(o)
    \/ \E o \in Orders : Retry(o)
    \/ \E o \in Orders : Handle(o)
    \/ \E o \in Orders : LoseHook(o)
    \/ \E o \in Orders : LoseAck(o)
    \/ \E o \in Orders : GetAck(o)
    \/ Settled

Spec == Init /\ [][Next]_vars

\* >>> GAP g10 (capstone): the least fairness that makes every paid order credited, each part tied to a real mechanism.
FairSpec == Spec                             \* GAP
\* <<< GAP g10
=============================================================================
