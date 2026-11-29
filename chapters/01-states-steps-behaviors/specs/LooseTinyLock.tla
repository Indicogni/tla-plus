\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE LooseTinyLock ----------------------------
(* TinyLock with one design change: the wheels turn whether the shackle is
   open or closed. Everything else is the same. It is the model a learner
   builds in the 01-02 Core task by deleting one guard from each turn. *)
EXTENDS Naturals

VARIABLES
    a, b,       \* the digit each wheel shows, 0 or 1
    shackle     \* "closed" or "open"

vars == << a, b, shackle >>

AtCode == a = 1 /\ b = 0

TypeOK ==
    /\ a \in 0..1
    /\ b \in 0..1
    /\ shackle \in {"closed", "open"}

Init ==
    /\ a = 0
    /\ b = 0
    /\ shackle = "closed"

\* The only change from TinyLock: no guard on the shackle.
TurnA ==
    /\ a' = (a + 1) % 2
    /\ UNCHANGED << b, shackle >>

TurnB ==
    /\ b' = (b + 1) % 2
    /\ UNCHANGED << a, shackle >>

Open ==
    /\ shackle = "closed"
    /\ AtCode
    /\ shackle' = "open"
    /\ UNCHANGED << a, b >>

Close ==
    /\ shackle = "open"
    /\ shackle' = "closed"
    /\ UNCHANGED << a, b >>

Next ==
    \/ TurnA
    \/ TurnB
    \/ Open
    \/ Close

Spec == Init /\ [][Next]_vars

\* Witness: open, with the wheels moved off the code. TinyLock never gets here.
OpenOffCode == shackle = "open" /\ ~AtCode
=============================================================================
