\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE RecodableDialLock ---------------------------
(* The builder's three-digit dial lock with a code button. While the shackle
   is open, SetCode makes the code whatever the wheels show, so the code
   changes and has to be part of the state: three more variables. Open
   compares the wheels with them instead of with a fixed 2-0-1. It is the
   model a learner builds in the 01-01 Core task. Everything else is the
   same as DialLock with Digits = 3. *)
EXTENDS Naturals

VARIABLES
    a, b, c,     \* the digit each wheel shows, 0 to 2
    ka, kb, kc,  \* the current code, one digit per wheel
    shackle      \* "closed" or "open"

vars == << a, b, c, ka, kb, kc, shackle >>

AtCode == a = ka /\ b = kb /\ c = kc

TypeOK ==
    /\ a \in 0..2
    /\ b \in 0..2
    /\ c \in 0..2
    /\ ka \in 0..2
    /\ kb \in 0..2
    /\ kc \in 0..2
    /\ shackle \in {"closed", "open"}

\* The lock leaves the factory at 0-0-0, closed, with the code 2-0-1.
Init ==
    /\ a = 0
    /\ b = 0
    /\ c = 0
    /\ ka = 2
    /\ kb = 0
    /\ kc = 1
    /\ shackle = "closed"

TurnA ==
    /\ a' = (a + 1) % 3
    /\ UNCHANGED << b, c, ka, kb, kc, shackle >>

TurnB ==
    /\ b' = (b + 1) % 3
    /\ UNCHANGED << a, c, ka, kb, kc, shackle >>

TurnC ==
    /\ c' = (c + 1) % 3
    /\ UNCHANGED << a, b, ka, kb, kc, shackle >>

Open ==
    /\ shackle = "closed"
    /\ AtCode
    /\ shackle' = "open"
    /\ UNCHANGED << a, b, c, ka, kb, kc >>

Close ==
    /\ shackle = "open"
    /\ shackle' = "closed"
    /\ UNCHANGED << a, b, c, ka, kb, kc >>

\* The new action: with the shackle open, the wheels become the code.
SetCode ==
    /\ shackle = "open"
    /\ ka' = a
    /\ kb' = b
    /\ kc' = c
    /\ UNCHANGED << a, b, c, shackle >>

Next ==
    \/ TurnA
    \/ TurnB
    \/ TurnC
    \/ Open
    \/ Close
    \/ SetCode

Spec == Init /\ [][Next]_vars

\* Witness: the lock is closed again with a code other than the factory's.
\* Reaching it takes an Open, a turn while open, a SetCode and a Close.
NewCodeLocked == shackle = "closed" /\ << ka, kb, kc >> # << 2, 0, 1 >>
=============================================================================
