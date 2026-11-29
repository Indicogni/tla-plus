\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE SpinLock -------------------------------
(* Two workers share one lock word. A worker takes the lock when it is
   free, writing its own name into it, works inside, and frees the lock on
   the way out. Taking the lock is one atomic step (a compare-and-swap). It
   abstracts away what the workers do inside and how long they spin. *)

\* The two workers, as strings, so that the module needs no constants.
Workers == {"a", "b"}

VARIABLES
    pc,     \* pc[w]: "idle" or "inside"
    lock    \* the worker that holds the lock, or "free"

vars == << pc, lock >>

TypeOK ==
    /\ pc \in [Workers -> {"idle", "inside"}]
    /\ lock \in Workers \cup {"free"}

Init ==
    /\ pc = [w \in Workers |-> "idle"]
    /\ lock = "free"

Acquire(w) ==
    /\ pc[w] = "idle"
    /\ lock = "free"
    /\ pc' = [pc EXCEPT ![w] = "inside"]
    /\ lock' = w

Release(w) ==
    /\ pc[w] = "inside"
    /\ pc' = [pc EXCEPT ![w] = "idle"]
    /\ lock' = "free"

Next ==
    \/ \E w \in Workers : Acquire(w)
    \/ \E w \in Workers : Release(w)

Spec == Init /\ [][Next]_vars

\* The requirement.
MutualExclusion == ~(pc["a"] = "inside" /\ pc["b"] = "inside")

\* >>> GAP g1 (warm-up): strengthen Inv until no step can break it. Keep MutualExclusion as one conjunct.
\* The lock word tells the truth about who is inside: a worker inside holds
\* it. Then a second worker can never find it free while the first is in.
Inv ==
    /\ MutualExclusion
    /\ \A w \in Workers : pc[w] = "inside" => lock = w
\* <<< GAP g1

\* Witness: somebody is inside.
Inside == \E w \in Workers : pc[w] = "inside"
=============================================================================
