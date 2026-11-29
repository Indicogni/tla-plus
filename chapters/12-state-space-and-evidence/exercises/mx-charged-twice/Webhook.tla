\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE Webhook -------------------------------
(* A payment provider calls the shop's webhook once per payment, and calls
   it again whenever it is unsure the first call arrived, so a call may be
   delivered any number of times. Two handler workers take calls off the
   queue. A worker first checks that the payment is not yet done, then, in
   a separate step, charges the order and marks the payment done. It
   abstracts away amounts, refunds and the provider's retry schedule. *)
EXTENDS Naturals

CONSTANTS
    Payments,   \* model values; the cfg uses 2, so the two workers can
                \* work on the same payment or on different ones
    Workers,    \* model values; the cfg uses 2, the smallest pair that can
                \* race
    None        \* a model value: "this worker holds no call"

VARIABLES
    calls,      \* the payments the provider has called about; a call stays
                \* deliverable for ever, which is how a repeat is modelled
    holding,    \* holding[w]: the payment worker w has checked, or None
    charged,    \* charged[p]: how many times order p has been charged
    done        \* the payments marked done

vars == << calls, holding, charged, done >>

TypeOK ==
    /\ calls \subseteq Payments
    /\ holding \in [Workers -> Payments \cup {None}]
    /\ charged \in [Payments -> 0..2]
    /\ done \subseteq Payments

Init ==
    /\ calls = {}
    /\ holding = [w \in Workers |-> None]
    /\ charged = [p \in Payments |-> 0]
    /\ done = {}

\* The provider calls about payment p.
Call(p) ==
    /\ p \notin calls
    /\ calls' = calls \cup {p}
    /\ UNCHANGED << holding, charged, done >>

\* >>> GAP g1 (mixed): a worker takes a call it may act on. Make sure no payment is charged twice.
Check(w, p) ==
    /\ holding[w] = None
    /\ p \in calls
    /\ p \notin done
    /\ TRUE                                  \* GAP
    /\ holding' = [holding EXCEPT ![w] = p]
    /\ UNCHANGED << calls, charged, done >>
\* <<< GAP g1

\* The worker charges the order it checked and marks the payment done.
Charge(w) ==
    /\ holding[w] # None
    /\ charged' = [charged EXCEPT ![holding[w]] = @ + 1]
    /\ done' = done \cup {holding[w]}
    /\ holding' = [holding EXCEPT ![w] = None]
    /\ UNCHANGED calls

\* Every payment is done and every worker is free: nothing is left to do.
\* Without this disjunct TLC would report the quiet shop as a deadlock.
Quiet ==
    /\ done = Payments
    /\ \A w \in Workers : holding[w] = None
    /\ UNCHANGED vars

Next ==
    \/ \E p \in Payments : Call(p)
    \/ \E w \in Workers, p \in Payments : Check(w, p)
    \/ \E w \in Workers : Charge(w)
    \/ Quiet

Spec == Init /\ [][Next]_vars

\* The shop's rule: no order is charged twice.
ChargedOnce == \A p \in Payments : charged[p] <= 1

\* Witness: every order charged, once.
AllCharged == \A p \in Payments : charged[p] = 1

\* Witness: both workers hold a checked payment at once, so neither one
\* waits for the other to finish.
BothBusy == \A w \in Workers : holding[w] # None
=============================================================================
