\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE GateRef --------------------------------
(* Receiving as the dock handbook describes it: each pallet is scanned, then
   booked, then acknowledged to the worker, one step at a time and in that
   order. No radio, no buffer, no crashes. This file is supplied: do not
   change it. *)

CONSTANT Scanners   \* the handhelds, the same set as the server's

VARIABLE pallet     \* each scanner's pallet: "unseen", "scanned", "booked" or "acknowledged"

Init == pallet = [s \in Scanners |-> "unseen"]

Scan(s) ==
    /\ pallet[s] = "unseen"
    /\ pallet' = [pallet EXCEPT ![s] = "scanned"]

Book(s) ==
    /\ pallet[s] = "scanned"
    /\ pallet' = [pallet EXCEPT ![s] = "booked"]

Acknowledge(s) ==
    /\ pallet[s] = "booked"
    /\ pallet' = [pallet EXCEPT ![s] = "acknowledged"]

Next == \E s \in Scanners : Scan(s) \/ Book(s) \/ Acknowledge(s)

Spec == Init /\ [][Next]_pallet

\* The handbook's promise: a scanned pallet is acknowledged sooner or later.
Liveness == \A s \in Scanners : (pallet[s] \in {"scanned", "booked"}) ~> (pallet[s] = "acknowledged")
=============================================================================
