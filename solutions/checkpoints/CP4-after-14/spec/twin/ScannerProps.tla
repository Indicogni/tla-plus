\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE ScannerProps ------------------------------
(* Your properties and your refinement mapping for the dock scanners. The
   grader checks Safety and Liveness on the reference spec and on every
   mutant, and Ref!Spec and Ref!Liveness on your spec. ScannerProps.live.cfg
   checks all of them on your spec, for your own runs. *)
EXTENDS Scanner

\* >>> GAP g1 (checkpoint): no scanner turns green unless the pallet is in the ledger, and nothing reaches the server that a scanner did not send. State it over the variables.
Safety ==
    \A s \in Scanners :
        /\ scanner[s] = "confirmed" => s \in ledger
        /\ <<"beep", s>> \in air => s \in ledger
        /\ s \in buffer \cup ledger => scanner[s] # "ready"
\* <<< GAP g1

\* >>> GAP g2 (checkpoint): every pallet that is scanned is confirmed to its scanner sooner or later.
Liveness == \A s \in Scanners : (scanner[s] = "reporting") ~> (scanner[s] = "confirmed")
\* <<< GAP g2

\* >>> GAP g3 (checkpoint): the mapping. Which state is each pallet in, as the dock handbook tells it, read off the server's variables?
Ref == INSTANCE GateRef WITH
    pallet <- [s \in Scanners |->
                  IF scanner[s] = "confirmed" THEN "acknowledged"
                  ELSE IF s \in ledger THEN "booked"
                  ELSE IF scanner[s] = "reporting" THEN "scanned"
                  ELSE "unseen"]
\* <<< GAP g3

\* For your own runs of ScannerProps.live.cfg: the cfg names these two.
FollowsHandbook == Ref!Spec
HandbookLiveness == Ref!Liveness
=============================================================================
