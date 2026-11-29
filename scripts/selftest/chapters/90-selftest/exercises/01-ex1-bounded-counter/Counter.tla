\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE Counter ----------------------------
(* A counter that climbs to Max and may be reset a bounded number of times.
   It exists to exercise the ./tla engine; it models nothing real. *)
EXTENDS Naturals

CONSTANTS
    Max,        \* the cfg uses 3: Inc then fires three times in a row
    MaxResets   \* the cfg uses 2: Reset then fires twice, so both actions repeat

VARIABLES count, resets

vars == << count, resets >>

TypeOK ==
    /\ count \in Nat
    /\ resets \in Nat

Init ==
    /\ count = 0
    /\ resets = 0

\* >>> GAP g1 (warm-up): Inc may fire only while the counter is below Max.
Inc ==
    /\ TRUE                                  \* GAP
    /\ count' = count + 1
    /\ UNCHANGED << resets >>
\* <<< GAP g1

Reset ==
    /\ count = Max
    /\ resets < MaxResets
    /\ count' = 0
    /\ resets' = resets + 1

Next ==
    \/ Inc
    \/ Reset

Spec == Init /\ [][Next]_vars

InBounds == count <= Max

NeverMax == count # Max

AtMax == count = Max /\ resets = MaxResets

EventuallyDone == <>(resets = MaxResets)
=============================================================================
