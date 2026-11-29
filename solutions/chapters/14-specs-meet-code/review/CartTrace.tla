\* UNTRUSTED FIXTURE. Part of a course review exercise built around a teammate's flawed pull request. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE CartTrace ------------------------------
(* Trace validation for the checkout service. Each log line is one event:
     {"ev": "add"}  {"ev": "remove"}  {"ev": "checkout", "total": 750}
   l counts the lines matched so far; the next one is Trace[l + 1]. *)
EXTENDS Naturals, Sequences, TraceLog

CONSTANTS Price, MaxItems

VARIABLES items, charged, open, l

vars == << items, charged, open, l >>

C == INSTANCE Cart

TypeOK ==
    /\ C!TypeOK
    /\ l \in 0..Len(Trace)

Init ==
    /\ C!Init
    /\ l = 0

MatchAdd ==
    /\ l < Len(Trace)
    /\ Trace[l + 1].ev = "add"
    /\ C!Add
    /\ l' = l + 1

MatchRemove ==
    /\ l < Len(Trace)
    /\ Trace[l + 1].ev = "remove"
    /\ C!Remove
    /\ l' = l + 1

MatchCheckout ==
    /\ l < Len(Trace)
    /\ Trace[l + 1].ev = "checkout"
    /\ C!Checkout
    /\ charged' = Trace[l + 1].total
    /\ l' = l + 1

Next ==
    \/ MatchAdd
    \/ MatchRemove
    \/ MatchCheckout

Spec == Init /\ [][Next]_vars

\* TLC reports this violated once every line has been matched.
TraceUnfinished == l < Len(Trace)
=============================================================================
