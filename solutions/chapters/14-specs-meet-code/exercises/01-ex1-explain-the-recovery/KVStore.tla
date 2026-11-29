\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE KVStore -------------------------------
(* A key-value store that survives crashes: the contract impl/kv.py is meant
   to meet. A put is acknowledged and durable in one step. A crash takes the
   server down and a recovery brings it back with every acknowledged value in
   place. A read changes nothing, so the spec has no Get action: a TraceSpec
   matches a logged read as a stuttering step that checks the value it saw.
   It abstracts away clients, the network, the disk format and timing. *)
EXTENDS Naturals

CONSTANTS
    Keys,   \* the keys; the cfgs use {"a", "b"}, the keys sim.py writes
    Vals    \* values a put may write; the cfgs use {1, 2}. Every key starts at 0.

VARIABLES
    store,  \* the value of each key, as a client would read it
    up      \* TRUE while the server answers requests

vars == << store, up >>

TypeOK ==
    /\ store \in [Keys -> Vals \cup {0}]
    /\ up \in BOOLEAN

Init ==
    /\ store = [k \in Keys |-> 0]
    /\ up = TRUE

\* The client's "ok" and the durable write are one step.
Put(k, v) ==
    /\ up
    /\ store' = [store EXCEPT ![k] = v]
    /\ UNCHANGED up

\* The environment: the server stops. Nothing it acknowledged is lost.
Crash ==
    /\ up
    /\ up' = FALSE
    /\ UNCHANGED store

\* >>> GAP g1 (warm-up): kv.py logs "recover" when the server comes back. Write the step that explains it.
Recover ==
    /\ ~up
    /\ up' = TRUE
    /\ UNCHANGED store
\* <<< GAP g1

Next ==
    \/ \E k \in Keys, v \in Vals : Put(k, v)
    \/ Crash
    \/ Recover

Spec == Init /\ [][Next]_vars

\* Witness: the server is down and still holds a written value, which needs a
\* put and then a crash.
DownWithData == ~up /\ \E k \in Keys : store[k] # 0
=============================================================================
