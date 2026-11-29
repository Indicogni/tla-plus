\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE CarParkLastCarStays -------------------------
(* The solution's CarPark with Leave guarded by cars > 1, so the last car
   can never leave. Kept to check the claim that CanLeave then fails. *)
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

Enter ==
    /\ barrier = "up"
    /\ cars' = cars + 1
    /\ barrier' = "down"
    /\ sign' = IF cars + 1 = 3 THEN "full" ELSE "free"

\* The one change: cars > 1 in place of cars > 0.
Leave ==
    /\ cars > 1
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
