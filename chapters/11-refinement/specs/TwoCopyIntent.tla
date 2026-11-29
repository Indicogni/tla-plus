\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE TwoCopyIntent -----------------------------
(* An intent that copied the design: it has a backup next to the store, and
   every write reaches both in the same step. Lesson 11-02 uses it to show
   what happens to a correct design checked against an intent that makes a
   design decision. It is a deliberately bad intent. *)

CONSTANTS
    Keys,   \* the keys; the cfg uses two model values
    Vals,   \* the values a client may write; the cfg uses two model values
    NoVal   \* a model value meaning "never written"

ASSUME NoVal \notin Vals

VARIABLES
    store,  \* the map from keys to values
    backup  \* a second copy, which the intent insists is always up to date

vars == << store, backup >>

Init ==
    /\ store = [k \in Keys |-> NoVal]
    /\ backup = [k \in Keys |-> NoVal]

Write(k, v) ==
    /\ store' = [store EXCEPT ![k] = v]
    /\ backup' = store'

Next == \E k \in Keys, v \in Vals : Write(k, v)

Spec == Init /\ [][Next]_vars
=============================================================================
