\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE Dishwasher -----------------------------
(* One run of a dishwasher program: fill, wash, drain, dry, done. After
   "done" the machine rests until someone opens it, which is outside this
   model. It abstracts away water, heat, detergent and time: each step moves
   the program on by one stage. *)
EXTENDS Naturals

VARIABLE stage  \* "fill", "wash", "drain", "dry" or "done"

vars == << stage >>

TypeOK == stage \in {"fill", "wash", "drain", "dry", "done"}

Init == stage = "fill"

Fill ==
    /\ stage = "fill"
    /\ stage' = "wash"

Wash ==
    /\ stage = "wash"
    /\ stage' = "drain"

Drain ==
    /\ stage = "drain"
    /\ stage' = "dry"

Dry ==
    /\ stage = "dry"
    /\ stage' = "done"

\* The program is over and the machine rests.
Finished ==
    /\ stage = "done"
    /\ UNCHANGED vars

Next ==
    \/ Fill
    \/ Wash
    \/ Drain
    \/ Dry
    \/ Finished

Spec == Init /\ [][Next]_vars /\ WF_vars(Next)

\* Two requirements from the product sheet.

\* >>> GAP g1 (core): "The program comes to rest in the done stage, and stays there for good."
Finishes == TRUE                             \* GAP
\* <<< GAP g1

\* >>> GAP g2 (core): "Whenever the dishes are being washed, they are dried at some later point."
WashLeadsToDry == TRUE                       \* GAP
\* <<< GAP g2

\* Witness: the program reaches drying, which needs three stages first.
Drying == stage = "dry"
=============================================================================
