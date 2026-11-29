\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE KeyCabinet -----------------------------
(* The key cabinet at a site office. Staff take a key from its hook and hang
   it back later; each person carries at most one key. It abstracts away
   which doors the keys open, and the sign-out sheet. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Keys,    \* the keys; the cfg uses the model values van and store
    Staff,   \* the people; the cfg uses s1 and s2, as many as keys, so every
             \* key can be out at once
    Hook     \* a model value: the key is on its hook

VARIABLES
    holder   \* holder[k] is the person carrying key k, or Hook

vars == << holder >>

TypeOK == holder \in [Keys -> Staff \cup {Hook}]

Init == holder = [k \in Keys |-> Hook]

\* Person p takes key k from its hook, if p carries no key yet.
Take(p, k) ==
    /\ holder[k] = Hook
    /\ \A j \in Keys : holder[j] # p
    /\ holder' = [holder EXCEPT ![k] = p]

\* >>> GAP g1 (mixed): only the person carrying key k can hang it back on its hook.
Return(p, k) ==
    /\ holder[k] = Hook                      \* GAP
    /\ holder' = [holder EXCEPT ![k] = Hook]
\* <<< GAP g1

Next ==
    \/ \E p \in Staff, k \in Keys : Take(p, k)
    \/ \E p \in Staff, k \in Keys : Return(p, k)

Spec == Init /\ [][Next]_vars

\* Nobody carries two keys.
OneKeyEach == \A p \in Staff : Cardinality({k \in Keys : holder[k] = p}) <= 1

\* An action property: a key goes back on its hook only from the person
\* carrying it. Checked on every step that changes holder.
HolderReturns == [][\A p \in Staff, k \in Keys : Return(p, k) => holder[k] = p]_holder

\* Witness: every key is out at once. That needs both Takes.
AllOut == \A k \in Keys : holder[k] # Hook

\* Checked by the course's cfg. Coverage counts an action as fired even when
\* its steps change nothing, and a Return that changes nothing also keeps
\* the deadlock check quiet, since TLC treats it as a step. So: whenever
\* Return(p, k) can happen, it can hang key k back on its hook and leave
\* every other key where it is.
ReturnHangsKey ==
    \A p \in Staff, k \in Keys :
        ENABLED Return(p, k) =>
            ENABLED (Return(p, k) /\ holder' = [holder EXCEPT ![k] = Hook])
=============================================================================
