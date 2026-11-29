\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------ MODULE CarParkFullAfterLeave ------------------------
(* The solution's CarPark with Leave leaving the sign unchanged. Kept to
   check the claim that FullMeansFull then fails with two cars inside. *)
EXTENDS Naturals

VARIABLES
    cars,       \* cars inside, 0 to 3
    barrier,    \* the entry barrier: "up" or "down"
    sign        \* the sign at the entrance: "free" or "full"

vars == << cars, barrier, sign >>

TypeOK ==
    /\ cars \in 0..3
    /\ barrier \in {"up", "down"}
    /\ sign \in {"free", "full"}

Init ==
    /\ cars = 0
    /\ barrier = "down"
    /\ sign = "free"

\* >>> GAP g1 (stretch): a car arrives at the entrance. If the sign says free, the barrier lifts. Nothing else changes.
Arrive ==
    /\ barrier = "down"
    /\ sign = "free"
    /\ barrier' = "up"
    /\ UNCHANGED << cars, sign >>
\* <<< GAP g1

\* >>> GAP g2 (stretch): with the barrier up, the car drives in: one more car inside, the barrier comes down, and the sign says full exactly when the car park now holds three.
Enter ==
    /\ barrier = "up"
    /\ cars' = cars + 1
    /\ barrier' = "down"
    /\ sign' = IF cars + 1 = 3 THEN "full" ELSE "free"
\* <<< GAP g2

\* >>> GAP g3 (stretch): a car leaves by the exit, which has no barrier. One car fewer, and the sign says free. The entry barrier is not affected.
Leave ==
    /\ cars > 0
    /\ cars' = cars - 1
    /\ UNCHANGED << barrier, sign >>
\* <<< GAP g3

Next ==
    \/ Arrive
    \/ Enter
    \/ Leave

Spec == Init /\ [][Next]_vars

\* The requirements. Each is a filter on states, written by the course.
FullMeansFull == sign = "full" => cars = 3
FreeMeansRoom == sign = "free" => cars < 3
NoLiftWhenFull == barrier = "up" => cars < 3

\* Witness: the car park fills up.
Full == cars = 3
=============================================================================
