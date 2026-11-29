\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE PickPack -------------------------------
(* An online shop and its warehouse, joined by a network that can lose,
   repeat and reorder messages. The shop asks for each order to be picked,
   pickers take one item per order off a shelf and pack it, and the shop
   marks an order shipped when it hears that it was packed. It abstracts
   away what the items are, addresses, couriers and time. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Orders,   \* the orders; the grader uses {o1, o2}, so two orders can be
              \* in the warehouse at once
    Pickers,  \* the pickers; the grader uses {p1, p2}, so two pickers can
              \* reach for the same order
    NoOne     \* a model value: nobody has picked the order, or the picker's
              \* hands are empty

\* The messages the network can carry. The network is a set: a message, once
\* sent, stays there and can be received again, in any order, or never.
Messages ==
    [type : {"pick"}, order : Orders]
        \cup [type : {"packed"}, order : Orders, by : Pickers]

VARIABLES
    net,      \* the set of messages ever sent
    status,   \* the shop's view of each order: "new", "waiting" or "shipped"
    picker,   \* the warehouse's record of who picked each order, or NoOne
    holding,  \* the order each picker has in hand, or NoOne
    stock     \* items left on the shelf; it starts with one per order

vars == << net, status, picker, holding, stock >>

TypeOK ==
    /\ net \subseteq Messages
    /\ status \in [Orders -> {"new", "waiting", "shipped"}]
    /\ picker \in [Orders -> Pickers \cup {NoOne}]
    /\ holding \in [Pickers -> Orders \cup {NoOne}]
    /\ stock \in 0..Cardinality(Orders)

\* >>> GAP g1 (checkpoint): the network is empty, every order is new, nobody has picked anything, every picker's hands are empty, and the shelf holds one item per order.
Init ==
    /\ net = {}
    /\ status = [o \in Orders |-> "new"]
    /\ picker = [o \in Orders |-> NoOne]
    /\ holding = [p \in Pickers |-> NoOne]
    /\ stock = Cardinality(Orders)
\* <<< GAP g1

\* >>> GAP g2 (checkpoint): the shop sends a pick request for a new order and starts waiting for it.
Place(o) ==
    /\ status[o] = "new"
    /\ net' = net \cup {[type |-> "pick", order |-> o]}
    /\ status' = [status EXCEPT ![o] = "waiting"]
    /\ UNCHANGED << picker, holding, stock >>
\* <<< GAP g2

\* >>> GAP g3 (checkpoint): a picker with empty hands receives a pick request and takes that order's item off the shelf, unless someone has already picked that order.
Pick(p, o) ==
    /\ holding[p] = NoOne
    /\ [type |-> "pick", order |-> o] \in net
    /\ picker[o] = NoOne
    /\ picker' = [picker EXCEPT ![o] = p]
    /\ holding' = [holding EXCEPT ![p] = o]
    /\ stock' = stock - 1
    /\ UNCHANGED << net, status >>
\* <<< GAP g3

\* >>> GAP g4 (checkpoint): the picker packs the order in hand and sends a message saying so.
Pack(p) ==
    /\ holding[p] # NoOne
    /\ net' = net \cup {[type |-> "packed", order |-> holding[p], by |-> p]}
    /\ holding' = [holding EXCEPT ![p] = NoOne]
    /\ picker' = [picker EXCEPT ![holding[p]] = NoOne]
    /\ UNCHANGED << status, stock >>
\* <<< GAP g4

\* >>> GAP g5 (checkpoint): the shop receives a packed message for an order it is waiting for and marks the order shipped.
Ship(o) ==
    /\ status[o] = "waiting"
    /\ \E m \in net : m.type = "packed" /\ m.order = o
    /\ status' = [status EXCEPT ![o] = "shipped"]
    /\ UNCHANGED << net, picker, holding, stock >>
\* <<< GAP g5

\* >>> GAP g6 (checkpoint): the next-state relation, and the spec in the shape of every spec.
Next ==
    \/ \E o \in Orders : Place(o)
    \/ \E p \in Pickers, o \in Orders : Pick(p, o)
    \/ \E p \in Pickers : Pack(p)
    \/ \E o \in Orders : Ship(o)

Spec == Init /\ [][Next]_vars
\* <<< GAP g6

\* The witness your cfg must reach: one order has shipped while a picker
\* still has the other in hand.
ShippedWhileBusy ==
    /\ \E o \in Orders : status[o] = "shipped"
    /\ \E p \in Pickers : holding[p] # NoOne
=============================================================================
