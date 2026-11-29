\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE TokenBucketTrace ---------------------------
(* The TraceSpec for the limiter's log:
     {"op": "tick", "t": 3}                   the clock moved to tick 3
     {"op": "req", "ok": true, "left": 1}     admitted; 1 token left
     {"op": "req", "ok": false}               turned away *)
EXTENDS Naturals, Sequences, TraceLog

CONSTANTS Burst, MaxTime

VARIABLES tokens, now, admitted, l

vars == << tokens, now, admitted, l >>

TB == INSTANCE TokenBucketProps

Entry == Trace[l + 1]

Is(op) ==
    /\ l < Len(Trace)
    /\ Entry.op = op

\* >>> GAP g2 (stretch): TypeOK and Init for the TraceSpec.
TypeOK == TRUE                               \* GAP
Init == FALSE                                \* GAP
\* <<< GAP g2

\* >>> GAP g3 (stretch): a tick, an admitted request (with the tokens the limiter says are left), and a refused one.
MatchTick == FALSE                           \* GAP
MatchAdmit == FALSE                          \* GAP
MatchRefuse == FALSE                         \* GAP
\* <<< GAP g3

Next ==
    \/ MatchTick
    \/ MatchAdmit
    \/ MatchRefuse

Spec == Init /\ [][Next]_vars

TraceUnfinished == l < Len(Trace)

\* The owner's property, checked during the replay.
ContractRateLimit == TB!RateLimit
=============================================================================
