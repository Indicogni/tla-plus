\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE CheckThenSpend ---------------------------
(* The design the stretch warns about: a worker checks that budget is left,
   and makes its call in a later step, without reserving anything. Kept in
   the solutions as the evidence for the README's claim. *)
EXTENDS Naturals

CONSTANTS
    Workers,    \* the cfg uses {w1, w2}, model values
    Budget      \* the cfg uses 3, as the stretch does

VARIABLES
    spent,      \* calls made so far, by anyone
    phase       \* phase[w]: "idle", or "checked" once w saw budget left

vars == << spent, phase >>

TypeOK ==
    /\ spent \in Nat
    /\ phase \in [Workers -> {"idle", "checked"}]

Init ==
    /\ spent = 0
    /\ phase = [w \in Workers |-> "idle"]

\* The check: some budget is left. Nothing is reserved.
Check(w) ==
    /\ phase[w] = "idle"
    /\ spent < Budget
    /\ phase' = [phase EXCEPT ![w] = "checked"]
    /\ UNCHANGED spent

\* The call, a step later, trusting the earlier check.
Spend(w) ==
    /\ phase[w] = "checked"
    /\ spent' = spent + 1
    /\ phase' = [phase EXCEPT ![w] = "idle"]

\* Nothing left to check and nobody about to call: nothing else happens.
Halt ==
    /\ spent >= Budget
    /\ \A w \in Workers : phase[w] = "idle"
    /\ UNCHANGED vars

Next ==
    \/ \E w \in Workers : Check(w)
    \/ \E w \in Workers : Spend(w)
    \/ Halt

Spec == Init /\ [][Next]_vars

NeverOverspent == spent <= Budget
=============================================================================
