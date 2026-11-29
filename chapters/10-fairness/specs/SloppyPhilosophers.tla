\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE SloppyPhilosophers ---------------------------
(* A teammate's copy of DiningPhilosophers with one change, marked CHANGED
   below: the second fork is taken without looking whether it is free. It
   exists to show that no fairness assumption can hide a safety bug. *)
EXTENDS Integers

CONSTANT N  \* philosophers, numbered 0..N-1; the cfg uses 3, the smallest
            \* table where one philosopher has two different neighbours who
            \* can take turns keeping a fork away from it

Phils == 0..(N - 1)
NoOne == -1     \* fork[f] = NoOne: fork f lies on the table

\* Philosopher p's two forks. Fork p is on its left, fork p + 1 on its right.
Left(p) == p
Right(p) == (p + 1) % N

\* The fork each philosopher reaches for first, and second.
First(p) == IF p = 0 THEN Right(p) ELSE Left(p)
Second(p) == IF p = 0 THEN Left(p) ELSE Right(p)

VARIABLES
    state,  \* state[p] is "thinking", "hungry", "holding" (one fork) or "eating"
    fork    \* fork[f] is the philosopher holding fork f, or NoOne

vars == << state, fork >>

TypeOK ==
    /\ state \in [Phils -> {"thinking", "hungry", "holding", "eating"}]
    /\ fork \in [Phils -> Phils \cup {NoOne}]

Init ==
    /\ state = [p \in Phils |-> "thinking"]
    /\ fork = [f \in Phils |-> NoOne]

\* Nothing forces a philosopher to get hungry: that is the environment.
GetHungry(p) ==
    /\ state[p] = "thinking"
    /\ state' = [state EXCEPT ![p] = "hungry"]
    /\ UNCHANGED fork

TakeFirst(p) ==
    /\ state[p] = "hungry"
    /\ fork[First(p)] = NoOne
    /\ state' = [state EXCEPT ![p] = "holding"]
    /\ fork' = [fork EXCEPT ![First(p)] = p]

\* CHANGED: no check that the second fork is on the table.
TakeSecond(p) ==
    /\ state[p] = "holding"
    /\ state' = [state EXCEPT ![p] = "eating"]
    /\ fork' = [fork EXCEPT ![Second(p)] = p]

PutDown(p) ==
    /\ state[p] = "eating"
    /\ state' = [state EXCEPT ![p] = "thinking"]
    /\ fork' = [fork EXCEPT ![Left(p)] = NoOne, ![Right(p)] = NoOne]

Next ==
    \/ \E p \in Phils : GetHungry(p)
    \/ \E p \in Phils : TakeFirst(p)
    \/ \E p \in Phils : TakeSecond(p)
    \/ \E p \in Phils : PutDown(p)

Spec == Init /\ [][Next]_vars

\* Weak fairness on everything a philosopher does once hungry. This is what
\* a preemptive time-slicing scheduler without strict priorities is designed
\* to give: a thread that can run, and stays able to run, eventually runs.
\* It is still an assumption, and a crashed or starved-out thread breaks it.
WFSpec ==
    /\ Spec
    /\ \A p \in Phils : WF_vars(TakeFirst(p))
    /\ \A p \in Phils : WF_vars(TakeSecond(p))
    /\ \A p \in Phils : WF_vars(PutDown(p))

\* Strong fairness on every action in Next, getting hungry included.
SFEverywhereSpec ==
    /\ Spec
    /\ \A p \in Phils : SF_vars(GetHungry(p))
    /\ \A p \in Phils : SF_vars(TakeFirst(p))
    /\ \A p \in Phils : SF_vars(TakeSecond(p))
    /\ \A p \in Phils : SF_vars(PutDown(p))

\* Safety: a philosopher who eats holds both of its forks, so two neighbours
\* never eat at once.
EatersHoldForks ==
    \A p \in Phils : state[p] = "eating" => (fork[Left(p)] = p /\ fork[Right(p)] = p)

\* Liveness: every hungry philosopher eventually eats.
NoStarvation == \A p \in Phils : (state[p] = "hungry") ~> (state[p] = "eating")

\* Liveness, weaker: if anyone is hungry, someone eventually eats.
SomeoneEats == (\E p \in Phils : state[p] = "hungry") ~> (\E p \in Phils : state[p] = "eating")

\* Witness: a philosopher eats while a neighbour holds one fork and waits.
\* It needs two philosophers to get hungry and three fork pick-ups.
EatsWhileNeighbourWaits ==
    \E p, q \in Phils : state[p] = "eating" /\ state[q] = "holding"
=============================================================================
