\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE HistoryLazyKV -----------------------------
(* LazyKV with a history variable, written, that records every value ever
   written to each key. Nothing in LazyKV reads it: no guard mentions it and
   no other variable is computed from it, so it changes no behavior of
   LazyKV. It only remembers, so that the mapping has something to point
   LooseKV's seen at. *)
EXTENDS LazyKV

VARIABLE written    \* for each key, every value written to it, NoVal included

HInit ==
    /\ Init
    /\ written = [k \in Keys |-> {NoVal}]

\* Each LazyKV action, plus what it does to the history. Only a write adds.
HWrite(k, v) ==
    /\ Write(k, v)
    /\ written' = [written EXCEPT ![k] = @ \cup {v}]

HSync(k) ==
    /\ Sync(k)
    /\ UNCHANGED written

HReadPrimary(k) ==
    /\ ReadPrimary(k)
    /\ UNCHANGED written

HReadReplica(k) ==
    /\ ReadReplica(k)
    /\ UNCHANGED written

HNext ==
    \/ \E k \in Keys, v \in Vals : HWrite(k, v)
    \/ \E k \in Keys : HSync(k)
    \/ \E k \in Keys : HReadPrimary(k)
    \/ \E k \in Keys : HReadReplica(k)

HSpec == HInit /\ [][HNext]_<< vars, written >>

Loose == INSTANCE LooseKV WITH store <- primary, seen <- written

LooseInit == Loose!Init
LooseStep == [][Loose!Next]_Loose!vars

\* Witness on the shadow: some key's seen holds both written values.
ShadowOverwritten == Loose!Overwritten
=============================================================================
