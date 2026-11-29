\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE ClockedKV -------------------------------
(* AtomicKV written by someone who counts time in steps: every write also
   swings a clock between "tick" and "tock". A behavior of this spec can still
   stutter, but any step that swings the clock must be a write. Lesson 11-04
   uses it to show what happens when a mapping ties that clock to every step
   of an implementation.

   A write here must change the key's value (store[k] # v). Without that
   guard, once a key holds a value, "write the value it already holds" would
   be a step that swings the beat and leaves the store alone, and a mapping
   could pass off any internal step of a design as such a write. With it,
   every step of ClockedKV that is not a stutter changes the store. *)

CONSTANTS
    Keys,   \* the keys; the cfgs use two model values
    Vals,   \* the values a client may write; the cfgs use two model values
    NoVal   \* a model value meaning "never written"

ASSUME NoVal \notin Vals

VARIABLES
    store,  \* the map from keys to values
    beat    \* "tick" or "tock"; it swings on every write

vars == << store, beat >>

TypeOK ==
    /\ store \in [Keys -> Vals \cup {NoVal}]
    /\ beat \in {"tick", "tock"}

Init ==
    /\ store = [k \in Keys |-> NoVal]
    /\ beat = "tick"

Write(k, v) ==
    /\ store[k] # v
    /\ store' = [store EXCEPT ![k] = v]
    /\ beat' = IF beat = "tick" THEN "tock" ELSE "tick"

Next == \E k \in Keys, v \in Vals : Write(k, v)

Spec == Init /\ [][Next]_vars

\* Witness: every key has been written at least once.
AllWritten == \A k \in Keys : store[k] # NoVal
=============================================================================
