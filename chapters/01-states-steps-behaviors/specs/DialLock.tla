\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE DialLock -------------------------------
(* A luggage lock with three numbered wheels and a shackle. A step turns one
   wheel one click, pulls the shackle open when the wheels show the code, or
   pushes it shut. It abstracts away the code-change button, forcing the
   lock, and how long anything takes. This is the TLA+ twin of the builder
   model labs/models/state-graph/DialLock.json. Chapter 02 writes its own
   variant, whose wheels turn both ways and jam while the shackle is open. *)
EXTENDS Naturals

CONSTANTS
    Digits  \* how many digits each wheel shows, 0 to Digits - 1.
            \* DialLock.cfg uses 3, the size of the builder model, small
            \* enough to see the whole graph. DialLock.real.cfg uses 10,
            \* a real lock. The code below needs at least 3.

ASSUME Digits \in 3..10

VARIABLES
    a, b, c,    \* the digit each wheel shows
    shackle     \* "closed" or "open"

vars == << a, b, c, shackle >>

\* The code is fixed in this model, so it is part of the rules, not the state.
AtCode == a = 2 /\ b = 0 /\ c = 1

TypeOK ==
    /\ a \in 0..(Digits - 1)
    /\ b \in 0..(Digits - 1)
    /\ c \in 0..(Digits - 1)
    /\ shackle \in {"closed", "open"}

Init ==
    /\ a = 0
    /\ b = 0
    /\ c = 0
    /\ shackle = "closed"

\* A wheel clicks forward one digit and wraps from the last back to 0.
\* Turning backwards is the same as turning forwards Digits - 1 times, so
\* leaving it out changes how many steps a path takes, not where it can go.
TurnA ==
    /\ a' = (a + 1) % Digits
    /\ UNCHANGED << b, c, shackle >>

TurnB ==
    /\ b' = (b + 1) % Digits
    /\ UNCHANGED << a, c, shackle >>

TurnC ==
    /\ c' = (c + 1) % Digits
    /\ UNCHANGED << a, b, shackle >>

Open ==
    /\ shackle = "closed"
    /\ AtCode
    /\ shackle' = "open"
    /\ UNCHANGED << a, b, c >>

\* Pushing the shackle shut works whatever the wheels show.
Close ==
    /\ shackle = "open"
    /\ shackle' = "closed"
    /\ UNCHANGED << a, b, c >>

Next ==
    \/ TurnA
    \/ TurnB
    \/ TurnC
    \/ Open
    \/ Close

Spec == Init /\ [][Next]_vars

\* Witness: the shackle is open and the wheels have moved off the code.
\* Reaching it takes an Open and then a turn while open.
OpenOffCode == shackle = "open" /\ ~AtCode
=============================================================================
