\* UNTRUSTED FOLDER. This file is course-written, not AI output: the course's check placed beside a canned AI fixture. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE CounterAsClaimed ---------------------------
(* The counter as the AI review describes it, course-written for 15-ai9:
   Release has no guard, so any worker may release the lock at any time.
   Everything else is Counter, unchanged. Used only to show that your Claim
   encodes the review's trace: on this module the trace must run to the end. *)
EXTENDS Naturals, FiniteSets

CONSTANTS Workers, NoOne

VARIABLES count, lock, pc, tmp

vars == << count, lock, pc, tmp >>

Init ==
    /\ count = 0
    /\ lock = NoOne
    /\ pc = [w \in Workers |-> "idle"]
    /\ tmp = [w \in Workers |-> 0]

Acquire(w) ==
    /\ pc[w] = "idle"
    /\ lock = NoOne
    /\ lock' = w
    /\ pc' = [pc EXCEPT ![w] = "locked"]
    /\ UNCHANGED << count, tmp >>

Read(w) ==
    /\ pc[w] = "locked"
    /\ tmp' = [tmp EXCEPT ![w] = count]
    /\ pc' = [pc EXCEPT ![w] = "read"]
    /\ UNCHANGED << count, lock >>

Write(w) ==
    /\ pc[w] = "read"
    /\ count' = tmp[w] + 1
    /\ pc' = [pc EXCEPT ![w] = "written"]
    /\ UNCHANGED << lock, tmp >>

\* As claimed: Release frees the lock whoever calls it.
Release(w) ==
    /\ lock' = NoOne
    /\ pc' = IF pc[w] = "written" THEN [pc EXCEPT ![w] = "finished"] ELSE pc
    /\ UNCHANGED << count, tmp >>

Next ==
    \/ \E w \in Workers : Acquire(w)
    \/ \E w \in Workers : Read(w)
    \/ \E w \in Workers : Write(w)
    \/ \E w \in Workers : Release(w)

Spec == Init /\ [][Next]_vars

NoLostUpdate == count = Cardinality({w \in Workers : pc[w] \in {"written", "finished"}})
=============================================================================
