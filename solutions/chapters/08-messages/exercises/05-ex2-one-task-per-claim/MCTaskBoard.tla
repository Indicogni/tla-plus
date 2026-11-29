\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCTaskBoard ------------------------------
(* Course-written evidence for EXPLAIN.md and the hints: the board takes the
   claim out of the network when it assigns a task, and keeps no other check.
   A worker still waiting for its grant claims again, and gets a second task. *)
EXTENDS TaskBoard

ForgettingAssign(w, t) ==
    /\ w \in claims
    /\ owner[t] = None
    /\ owner' = [owner EXCEPT ![t] = w]
    /\ grants' = grants \cup {[worker |-> w, task |-> t]}
    /\ claims' = claims \ {w}
    /\ UNCHANGED holding

ForgettingNext ==
    \/ \E w \in Workers : Claim(w)
    \/ \E w \in Workers, t \in Tasks : ForgettingAssign(w, t)
    \/ \E w \in Workers, t \in Tasks : Start(w, t)
    \/ Finished

ForgettingSpec == Init /\ [][ForgettingNext]_vars
=============================================================================
