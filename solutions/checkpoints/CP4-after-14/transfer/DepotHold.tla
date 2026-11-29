\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE DepotHold ------------------------------
(* Evidence for transfer probe 1, not a lesson model. An order needs stock
   from two depots. The order service asks both to hold stock; each depot
   holds or refuses. If both hold, the service tells both to ship, otherwise
   both to release. A depot that holds waits for that word and decides
   nothing on its own. The service may crash at any moment and never comes
   back. Abstracted away: quantities, other orders, the network. *)

CONSTANT Depots     \* the cfgs use {north, south}

VARIABLES
    depot,      \* each depot: "asked", "holding", "refused", "shipped" or "released"
    service     \* the order service: "collecting", "ship", "release" or "crashed"

vars == << depot, service >>

TypeOK ==
    /\ depot \in [Depots -> {"asked", "holding", "refused", "shipped", "released"}]
    /\ service \in {"collecting", "ship", "release", "crashed"}

Init ==
    /\ depot = [d \in Depots |-> "asked"]
    /\ service = "collecting"

Hold(d) ==
    /\ depot[d] = "asked"
    /\ depot' = [depot EXCEPT ![d] = "holding"]
    /\ UNCHANGED service

Refuse(d) ==
    /\ depot[d] = "asked"
    /\ depot' = [depot EXCEPT ![d] = "refused"]
    /\ UNCHANGED service

DecideShip ==
    /\ service = "collecting"
    /\ \A d \in Depots : depot[d] = "holding"
    /\ service' = "ship"
    /\ UNCHANGED depot

DecideRelease ==
    /\ service = "collecting"
    /\ \E d \in Depots : depot[d] = "refused"
    /\ service' = "release"
    /\ UNCHANGED depot

Ship(d) ==
    /\ service = "ship"
    /\ depot[d] = "holding"
    /\ depot' = [depot EXCEPT ![d] = "shipped"]
    /\ UNCHANGED service

Release(d) ==
    /\ service = "release"
    /\ depot[d] = "holding"
    /\ depot' = [depot EXCEPT ![d] = "released"]
    /\ UNCHANGED service

Crash ==
    /\ service \in {"collecting", "ship", "release"}
    /\ service' = "crashed"
    /\ UNCHANGED depot

Next ==
    \/ \E d \in Depots : Hold(d)
    \/ \E d \in Depots : Refuse(d)
    \/ DecideShip
    \/ DecideRelease
    \/ \E d \in Depots : Ship(d)
    \/ \E d \in Depots : Release(d)
    \/ Crash

Spec == Init /\ [][Next]_vars

\* Never one depot shipping while the other releases.
NeverHalfShipped ==
    ~(\E d, e \in Depots : depot[d] = "shipped" /\ depot[e] = "released")

\* Witness: a depot is stuck holding stock for a service that crashed.
BlockedHolding ==
    /\ service = "crashed"
    /\ \E d \in Depots : depot[d] = "holding"
=============================================================================
