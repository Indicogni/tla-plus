\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE TinyLock -------------------------------
(* A cheap lock with two wheels that show 0 or 1, and a shackle. While the
   shackle is open, the wheels jam and cannot turn. It abstracts away
   everything but the wheels and the shackle. This is the TLA+ twin of the
   builder model labs/models/state-graph/TinyLock.json, small enough to
   draw by hand. *)
EXTENDS Naturals

VARIABLES
    a, b,       \* the digit each wheel shows, 0 or 1
    shackle     \* "closed" or "open"

vars == << a, b, shackle >>

\* The code is 1-0. It never changes, so it is part of the rules.
AtCode == a = 1 /\ b = 0

TypeOK ==
    /\ a \in 0..1
    /\ b \in 0..1
    /\ shackle \in {"closed", "open"}

Init ==
    /\ a = 0
    /\ b = 0
    /\ shackle = "closed"

\* A wheel flips between 0 and 1, but only while the shackle is closed.
TurnA ==
    /\ shackle = "closed"
    /\ a' = (a + 1) % 2
    /\ UNCHANGED << b, shackle >>

TurnB ==
    /\ shackle = "closed"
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

\* Witness: the lock has been opened. It takes a turn and an Open.
Opened == shackle = "open"
=============================================================================
