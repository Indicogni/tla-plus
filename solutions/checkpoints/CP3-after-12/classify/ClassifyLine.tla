\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE ClassifyLine ------------------------------
(* Evidence for classify items 4, 6 and 9 of CP3. A caller redials a phone
   line that other callers keep taking and freeing. Abstracted away: who the
   other callers are, how long a call lasts, and what is said. *)

VARIABLES
    line,   \* "free" or "busy": other callers take and free it
    caller  \* "redialling" or "connected"

vars == << line, caller >>

TypeOK ==
    /\ line \in {"free", "busy"}
    /\ caller \in {"redialling", "connected"}

Init ==
    /\ line = "free"
    /\ caller = "redialling"

\* Another caller takes the line or puts the phone down. Once our caller is
\* connected the model stops caring about the line.
Flip ==
    /\ caller = "redialling"
    /\ line' = IF line = "free" THEN "busy" ELSE "free"
    /\ UNCHANGED caller

\* Our caller dials and gets through, which needs a free line.
Dial ==
    /\ caller = "redialling"
    /\ line = "free"
    /\ caller' = "connected"
    /\ UNCHANGED line

Next == Flip \/ Dial

Spec == Init /\ [][Next]_vars

\* Item 4, word for word: weak fairness on both actions, and the two
\* formulas the item asks about.
WFSpec == Spec /\ WF_vars(Flip) /\ WF_vars(Dial)
OftenFree == []<>(line = "free")
FreeForGood == <>[](line = "free")

\* Item 6, word for word: a temporal formula, a liveness property.
GetsThrough == (caller = "redialling") ~> (caller = "connected")

\* Witness: the caller got through.
Connected == caller = "connected"
=============================================================================
