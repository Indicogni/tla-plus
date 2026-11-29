\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE Vault --------------------------------
(* A vault door with a several-key rule, as an assistant wrote it and
   claimed correct. Each key holder turns or returns a key; the door opens
   only when every key is turned, and keys can be returned only while the
   door is closed. It abstracts away who holds which key and alarms. *)
EXTENDS Naturals

CONSTANT Keys           \* key holders; how many is the cfg's business

VARIABLES
    turned,             \* keys currently turned
    door                \* "closed" or "open"

vars == << turned, door >>

TypeOK ==
    /\ turned \subseteq Keys
    /\ door \in {"closed", "open"}

Init ==
    /\ turned = {}
    /\ door = "closed"

TurnKey(k) ==
    /\ k \notin turned
    /\ turned' = turned \cup {k}
    /\ UNCHANGED door

ReturnKey(k) ==
    /\ k \in turned
    /\ door = "closed"
    /\ turned' = turned \ {k}
    /\ UNCHANGED door

Open ==
    /\ door = "closed"
    /\ turned = Keys
    /\ door' = "open"
    /\ UNCHANGED turned

Close ==
    /\ door = "open"
    /\ door' = "closed"
    /\ UNCHANGED turned

Next ==
    \/ \E k \in Keys : TurnKey(k)
    \/ \E k \in Keys : ReturnKey(k)
    \/ Open
    \/ Close

Spec == Init /\ [][Next]_vars

\* >>> GAP g1 (core): the rule as a state predicate: the door is open only if ...
Safe == TRUE                                 \* GAP
\* <<< GAP g1

\* Witness: the door has been opened.
Opened == door = "open"
=============================================================================
