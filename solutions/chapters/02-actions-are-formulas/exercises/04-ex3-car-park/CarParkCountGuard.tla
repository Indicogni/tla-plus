\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE CarParkCountGuard --------------------------
(* The solution's CarPark with Enter guarded by the count instead of the
   barrier. Kept to check the claim that OneCarAtATime then fails. *)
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

Arrive ==
    /\ barrier = "down"
    /\ sign = "free"
    /\ barrier' = "up"
    /\ UNCHANGED << cars, sign >>

\* The one change: cars < 3 in place of barrier = "up".
Enter ==
    /\ cars < 3
    /\ cars' = cars + 1
    /\ barrier' = "down"
    /\ sign' = IF cars + 1 = 3 THEN "full" ELSE "free"

Leave ==
    /\ cars > 0
    /\ cars' = cars - 1
    /\ sign' = "free"
    /\ UNCHANGED barrier

Next ==
    \/ Arrive
    \/ Enter
    \/ Leave

Spec == Init /\ [][Next]_vars

FullMeansFull == sign = "full" => cars = 3
FreeMeansRoom == sign = "free" => cars < 3
NoLiftWhenFull == barrier = "up" => cars < 3

OneCarAtATime ==
    [][/\ cars' \in {cars - 1, cars, cars + 1}
       /\ cars' > cars => barrier = "up"
       /\ cars' < cars => barrier' = barrier]_vars

CanLeave == cars > 0 => ENABLED (Next /\ cars' = cars - 1)

Full == cars = 3
=============================================================================
