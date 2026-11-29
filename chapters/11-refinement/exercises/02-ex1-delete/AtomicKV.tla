\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE AtomicKV -------------------------------
(* The intent of a key-value store: a write replaces the value of one key,
   all at once, and a delete returns one key to "never written". It abstracts
   away replicas, messages, clients, reads, failures and time. *)

CONSTANTS
    Keys,   \* the keys; the cfgs use two model values, so a change to one key
            \* can be told apart from a change to both
    Vals,   \* the values a client may write; the cfgs use two model values
    NoVal   \* a model value meaning "never written", and now also "deleted"

ASSUME NoVal \notin Vals

VARIABLE store  \* the map from keys to values

vars == << store >>

TypeOK == store \in [Keys -> Vals \cup {NoVal}]

Init == store = [k \in Keys |-> NoVal]

Write(k, v) ==
    /\ store' = [store EXCEPT ![k] = v]

\* >>> GAP g1 (warm-up): delete key k, if it holds a value. No other key changes.
Delete(k) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g1

Next ==
    \/ \E k \in Keys, v \in Vals : Write(k, v)
    \/ \E k \in Keys : Delete(k)

Spec == Init /\ [][Next]_vars

\* Witness: every key has been written.
AllWritten == \A k \in Keys : store[k] # NoVal

\* The course's checks of your Delete. No step changes more than one key; a
\* step that Delete(k) allows takes key k, and only key k, back to NoVal; and
\* a key that holds a value can always be deleted.
OneKeyPerStep == [][\E k \in Keys : \A j \in Keys \ {k} : store'[j] = store[j]]_vars

DeleteClears == [][\A k \in Keys : Delete(k) => store' = [store EXCEPT ![k] = NoVal]]_vars

DeleteAvailable ==
    \A k \in Keys : store[k] # NoVal => ENABLED (Delete(k) /\ store' # store)
=============================================================================
