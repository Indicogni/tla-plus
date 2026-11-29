\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE MCVault --------------------------------
(* The course's checks of your Safe. BrokenSpec is a vault whose door opens
   one key early, as soon as every key but one is turned: your Safe must be
   violated there. ProbeSpec starts in every state with the door open and
   some key not turned, and stays there: your Safe must be false in each.
   Leave this file and its cfgs as they are. *)
EXTENDS Vault, FiniteSets

OpenEarly ==
    /\ door = "closed"
    /\ Cardinality(turned) = Cardinality(Keys) - 1
    /\ door' = "open"
    /\ UNCHANGED turned

BrokenNext ==
    \/ \E k \in Keys : TurnKey(k)
    \/ \E k \in Keys : ReturnKey(k)
    \/ OpenEarly
    \/ Close

BrokenSpec == Init /\ [][BrokenNext]_vars

ProbeInit ==
    /\ door = "open"
    /\ turned \in (SUBSET Keys) \ {Keys}

ProbeSpec == ProbeInit /\ [][UNCHANGED vars]_vars

\* Violated in any probe state where your Safe holds.
NotSafe == ~Safe
=============================================================================
