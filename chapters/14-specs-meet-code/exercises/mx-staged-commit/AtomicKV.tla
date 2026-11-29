\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE AtomicKV -------------------------------
(* The one-line intent of a key-value store: a write takes effect in one
   step, and a read returns the latest write. It abstracts away replicas,
   phases, failures and timing. *)
EXTENDS Naturals

CONSTANTS
    Keys,   \* the cfgs use {"a", "b"}
    Vals    \* the cfgs use {1, 2}. Every key starts at 0.

VARIABLE store

vars == << store >>

TypeOK == store \in [Keys -> Vals \cup {0}]

Init == store = [k \in Keys |-> 0]

Write(k, v) == store' = [store EXCEPT ![k] = v]

Next == \E k \in Keys, v \in Vals : Write(k, v)

Spec == Init /\ [][Next]_vars
=============================================================================
