\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE Turnstile ------------------------------
(* A coin-operated turnstile. A coin unlocks the arm; a person pushes through
   and the arm locks again. It counts the people who have passed, up to 3. *)
EXTENDS Naturals

VARIABLES
    arm,        \* "locked" or "unlocked"
    passed      \* people who have gone through

vars == << arm, passed >>

Init ==
    /\ arm = "locked"
    /\ passed = 0

Coin ==
    /\ arm = "locked"
    /\ passed < 3
    /\ arm' = "unlocked"
    /\ UNCHANGED passed

Push ==
    /\ arm = "unlocked"
    /\ arm' = "locked"
    /\ passed' = passed + 1

Reset ==
    /\ arm = "locked"
    /\ passed = 3
    /\ passed' = 0
    /\ UNCHANGED arm

Next == Coin \/ Push \/ Reset

Spec == Init /\ [][Next]_vars

TypeOK ==
    /\ arm \in {"locked", "unlocked"}
    /\ passed \in 0..3

ThreeThrough == passed = 3
=============================================================================
