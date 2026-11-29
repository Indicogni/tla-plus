\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE CounterTrace -----------------------------
(* The TraceSpec for the counter service. Each increment is logged as two
   lines, written at the moment each half happens:
     {"op": "read",  "w": "w1", "x": 4}    worker w1 read the value 4
     {"op": "write", "w": "w1", "x": 5}    worker w1 wrote the value 5
   The contract, Counter, has one step per increment. *)
EXTENDS Naturals, Sequences, TraceLog

CONSTANT Workers

VARIABLES x, l

vars == << x, l >>

C == INSTANCE Counter

\* The next entry. Read it only after checking l < Len(Trace).
Entry == Trace[l + 1]

\* >>> GAP g1 (core): TypeOK, and the initial state: the counter's own, with no line matched yet.
TypeOK == TRUE                               \* GAP
Init == FALSE                                \* GAP
\* <<< GAP g1

\* >>> GAP g2 (core): a read line: is it next, which worker, and what may it change?
MatchRead == FALSE                           \* GAP
\* <<< GAP g2

\* >>> GAP g3 (core): a write line: which step of Counter is it, and what must its value be?
MatchWrite == FALSE                          \* GAP
\* <<< GAP g3

Next ==
    \/ MatchRead
    \/ MatchWrite

Spec == Init /\ [][Next]_vars

TraceUnfinished == l < Len(Trace)
=============================================================================
