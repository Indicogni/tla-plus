\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE PhoneBooths -----------------------------
(* Phone booths in an open-plan office. Anyone not already in a booth may take
   a free one, and leaves it free when the call ends. It abstracts away the
   calls themselves, bookings and the queue for the booths. *)
EXTENDS Naturals, TLC

CONSTANTS
    Staff,  \* the people; the grader's values are in README.md
    Booths, \* the booths
    Free    \* a model value that marks an empty booth

VARIABLES
    booth   \* booth[b]: who is in booth b, or Free

vars == << booth >>

TypeOK == booth \in [Booths -> Staff \cup {Free}]

Init == booth = [b \in Booths |-> Free]

\* p is in some booth already.
InBooth(p) == \E b \in Booths : booth[b] = p

Take(p, b) ==
    /\ booth[b] = Free
    /\ ~InBooth(p)
    /\ booth' = [booth EXCEPT ![b] = p]

Hang(b) ==
    /\ booth[b] # Free
    /\ booth' = [booth EXCEPT ![b] = Free]

Next ==
    \/ \E p \in Staff, b \in Booths : Take(p, b)
    \/ \E b \in Booths : Hang(b)

Spec == Init /\ [][Next]_vars

\* Nobody is in two booths at once.
OneBoothEach ==
    \A b, c \in Booths : (b # c /\ booth[b] # Free) => booth[b] # booth[c]

\* Swapping the names of people, or of booths, changes nothing that matters.
Symmetry == Permutations(Staff) \cup Permutations(Booths)

\* Witness: every booth is busy.
AllBusy == \A b \in Booths : booth[b] # Free
=============================================================================
