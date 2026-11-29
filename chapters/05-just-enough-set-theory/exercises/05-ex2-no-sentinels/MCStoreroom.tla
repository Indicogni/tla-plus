\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCStoreroom -----------------------------
(* The course's own check of your TypeOK. It runs the teammate's Ship, which
   writes the string "empty" into qty. A TypeOK that says what kind of value
   a bin holds must notice, in the state where the string appears. TLC will
   not compare a string with numbers, so it stops with an error inside
   TypeOK rather than a violation; either way it names TypeOK and the value.
   Leave this file as it is. *)
EXTENDS Storeroom

\* The teammate's Ship, kept here so your TypeOK can be tested against it.
SentinelShip(b) ==
    /\ qty[b] > 0
    /\ qty' = [qty EXCEPT ![b] = IF @ = 1 THEN "empty" ELSE @ - 1]

SentinelNext ==
    \/ \E b \in Bins : Receive(b)
    \/ \E b \in Bins : SentinelShip(b)

SentinelSpec == Init /\ [][SentinelNext]_vars
=============================================================================
