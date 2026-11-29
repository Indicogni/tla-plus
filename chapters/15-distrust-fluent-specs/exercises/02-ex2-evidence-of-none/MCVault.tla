\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE MCVault --------------------------------
(* The course's broken vault, for judging your Safe: the door opens one key
   early, as soon as every key but one is turned. Your Safe must be violated
   here. Leave this file and MCVault.cfg as they are. *)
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
=============================================================================
