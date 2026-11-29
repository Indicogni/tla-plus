\* UNTRUSTED FIXTURE. Part of a course review exercise built around a teammate's flawed pull request. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE StockReservation --------------------------
(* Reserving stock for one order across warehouses, with two-phase commit.
   Each warehouse holds the items and votes; a coordinator commits the
   order if every warehouse said yes, and aborts it otherwise. A warehouse
   that has held stock for too long without hearing anything gives up and
   releases it, so a slow coordinator cannot tie up stock forever. Messages
   sit in a set. Abstracts away item counts, real timeouts and crashes. *)
EXTENDS Naturals

CONSTANT Warehouses \* the cfg uses {w1}: the logic is per warehouse, and one
                    \* warehouse keeps the run fast while iterating

VARIABLES
    wh,     \* wh[w]: "open", "held" (voted yes), "reserved" or "released"
    coord,  \* the coordinator's decision: "collecting", "committed" or "aborted"
    yes,    \* the yes votes the coordinator has counted
    net     \* every message ever sent

vars == << wh, coord, yes, net >>

Final == {"reserved", "released"}

TypeOK ==
    /\ wh \in [Warehouses -> {"open", "held", "reserved", "released"}]
    /\ coord \in {"collecting", "committed", "aborted"}
    /\ yes \subseteq Warehouses
    /\ net \subseteq ([kind : {"yes"}, from : Warehouses] \cup [kind : {"commit", "abort"}])

Init ==
    /\ wh = [w \in Warehouses |-> "open"]
    /\ coord = "collecting"
    /\ yes = {}
    /\ net = {}

\* The warehouse has the items: it holds them and votes yes.
Hold(w) ==
    /\ wh[w] = "open"
    /\ wh' = [wh EXCEPT ![w] = "held"]
    /\ net' = net \cup {[kind |-> "yes", from |-> w]}
    /\ UNCHANGED << coord, yes >>

\* The warehouse is out of stock: it releases at once.
OutOfStock(w) ==
    /\ wh[w] = "open"
    /\ wh' = [wh EXCEPT ![w] = "released"]
    /\ UNCHANGED << coord, yes, net >>

\* A held reservation that waited too long is released, so stock is never
\* stuck behind a slow coordinator.
GiveUp(w) ==
    /\ wh[w] = "held"
    /\ wh' = [wh EXCEPT ![w] = "released"]
    /\ UNCHANGED << coord, yes, net >>

Tally(w) ==
    /\ coord = "collecting"
    /\ [kind |-> "yes", from |-> w] \in net
    /\ w \notin yes
    /\ yes' = yes \cup {w}
    /\ UNCHANGED << wh, coord, net >>

Commit ==
    /\ coord = "collecting"
    /\ yes = Warehouses
    /\ coord' = "committed"
    /\ net' = net \cup {[kind |-> "commit"]}
    /\ UNCHANGED << wh, yes >>

Abort ==
    /\ coord = "collecting"
    /\ coord' = "aborted"
    /\ net' = net \cup {[kind |-> "abort"]}
    /\ UNCHANGED << wh, yes >>

Confirm(w) ==
    /\ [kind |-> "commit"] \in net
    /\ wh[w] = "held"
    /\ wh' = [wh EXCEPT ![w] = "reserved"]
    /\ UNCHANGED << coord, yes, net >>

Cancel(w) ==
    /\ [kind |-> "abort"] \in net
    /\ wh[w] \in {"open", "held"}
    /\ wh' = [wh EXCEPT ![w] = "released"]
    /\ UNCHANGED << coord, yes, net >>

\* Every warehouse is done: the order is settled.
Settled ==
    /\ \A w \in Warehouses : wh[w] \in Final
    /\ UNCHANGED vars

Next ==
    \/ \E w \in Warehouses : Hold(w)
    \/ \E w \in Warehouses : OutOfStock(w)
    \/ \E w \in Warehouses : GiveUp(w)
    \/ \E w \in Warehouses : Tally(w)
    \/ Commit
    \/ Abort
    \/ \E w \in Warehouses : Confirm(w)
    \/ \E w \in Warehouses : Cancel(w)
    \/ Settled

Spec == Init /\ [][Next]_vars

\* No order is reserved in one warehouse and released in another.
Consistent ==
    \A v, w \in Warehouses : ~(wh[v] = "reserved" /\ wh[w] = "released")

\* Witnesses: the order goes through everywhere; and a warehouse that held
\* stock releases it after the coordinator's abort.
AllReserved == \A w \in Warehouses : wh[w] = "reserved"
ReleasedAfterAbort ==
    /\ coord = "aborted"
    /\ \E w \in Warehouses : wh[w] = "released" /\ [kind |-> "yes", from |-> w] \in net
=============================================================================
