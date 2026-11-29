\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCNoPromise ----------------------------
(* Evidence for EXPLAIN.md: Accept without the guard that compares
   promised[a] with b. *)
EXTENDS SingleDecree

AcceptNoPromise(a, b) ==
    /\ proposal[b] # None
    /\ \A vt \in votes : ~(vt.acc = a /\ vt.bal = b)
    /\ votes' = votes \cup {[acc |-> a, bal |-> b, val |-> proposal[b]]}
    /\ promised' = [promised EXCEPT ![a] = b]
    /\ UNCHANGED proposal

NoPromiseNext ==
    \/ \E a \in Acceptors, b \in Ballots : Promise(a, b)
    \/ \E b \in Ballots, v \in Values : Propose(b, v)
    \/ \E a \in Acceptors, b \in Ballots : AcceptNoPromise(a, b)

NoPromiseSpec == Init /\ [][NoPromiseNext]_vars
=============================================================================
