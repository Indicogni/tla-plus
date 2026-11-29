\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE KeyCabinet ------------------------------
(* A car-rental desk keeps car keys in a cabinet. Two clerks each hand one
   key to a customer and later put it back. It abstracts away cars,
   customers and paperwork. *)
EXTENDS Naturals

CONSTANTS
    Clerks,  \* the clerks; the cfgs use {c1, c2}, so two keys can be out
    Keys,    \* the keys; the cfgs use {k1, k2, k3}, more keys than clerks
    NoKey    \* a model value: the clerk holds no key

(* --algorithm KeyCabinet
variables cabinet = Keys;

process clerk \in Clerks
variables key = NoKey;
begin
  HandOut: with k \in cabinet do
             key := k;
             cabinet := cabinet \ {k};
           end with;
  PutBack: cabinet := cabinet \cup {key};
           key := NoKey;
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, cabinet, key

vars == << pc, cabinet, key >>

ProcSet == (Clerks)

Init == (* Global variables *)
        /\ cabinet = Keys
        (* Process clerk *)
        /\ key = [self \in Clerks |-> NoKey]
        /\ pc = [self \in ProcSet |-> "HandOut"]

HandOut(self) == /\ pc[self] = "HandOut"
                 /\ \E k \in cabinet:
                      /\ key' = [key EXCEPT ![self] = k]
                      /\ cabinet' = cabinet \ {k}
                 /\ pc' = [pc EXCEPT ![self] = "PutBack"]

PutBack(self) == /\ pc[self] = "PutBack"
                 /\ cabinet' = (cabinet \cup {key[self]})
                 /\ key' = [key EXCEPT ![self] = NoKey]
                 /\ pc' = [pc EXCEPT ![self] = "Done"]

clerk(self) == HandOut(self) \/ PutBack(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in Clerks: clerk(self))
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

\* Witnesses: two keys out at once, and both clerks finished with every key
\* back in the cabinet.
TwoKeysOut == \A c \in Clerks : key[c] # NoKey
AllBack == (\A c \in Clerks : pc[c] = "Done") /\ cabinet = Keys
=============================================================================
