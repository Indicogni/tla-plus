\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE ClassifyRecords ----------------------------
(* Evidence for classify item 7 of CP2. A shop sends pick requests
   to a warehouse over a set network, and the warehouse confirms each order
   it receives a request for. Abstracted away: everything after the pick. *)
EXTENDS Naturals

CONSTANT Orders   \* model values; the cfgs use {o1, o2}, so the set the
                  \* colon form sends holds two records, not one

\* The set of every pick request: a set of records, one per order.
Messages == [type : {"pick"}, order : Orders]

VARIABLES
    net,      \* the set of messages ever sent
    status    \* the shop's view of each order: "new", "waiting" or "done"

vars == << net, status >>

TypeOK ==
    /\ net \subseteq Messages
    /\ status \in [Orders -> {"new", "waiting", "done"}]

Init ==
    /\ net = {}
    /\ status = [o \in Orders |-> "new"]

\* Sends one record: the request for order o.
Place(o) ==
    /\ status[o] = "new"
    /\ net' = net \cup {[type |-> "pick", order |-> o]}
    /\ status' = [status EXCEPT ![o] = "waiting"]

\* Item 7, word for word: the colon form, so the thing sent is a set.
PlaceColon(o) ==
    /\ status[o] = "new"
    /\ net' = net \cup {[type : {"pick"}, order : Orders]}
    /\ status' = [status EXCEPT ![o] = "waiting"]

Confirm(o) ==
    /\ status[o] = "waiting"
    /\ [type |-> "pick", order |-> o] \in net
    /\ status' = [status EXCEPT ![o] = "done"]
    /\ UNCHANGED net

\* Every order confirmed: the end of the model, not a bug.
Finished ==
    /\ \A o \in Orders : status[o] = "done"
    /\ UNCHANGED vars

Next ==
    \/ \E o \in Orders : Place(o) \/ Confirm(o)
    \/ Finished

NextColon ==
    \/ \E o \in Orders : PlaceColon(o) \/ Confirm(o)
    \/ Finished

Spec == Init /\ [][Next]_vars

SpecColon == Init /\ [][NextColon]_vars

\* Witness: every order confirmed.
AllDone == \A o \in Orders : status[o] = "done"
=============================================================================
