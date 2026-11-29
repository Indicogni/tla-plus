\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE Toaster ------------------------------
(* A pop-up toaster. Push the lever down and the element heats; when the
   toast is done the element switches off and the lever pops up. It
   abstracts away the bread, the browning dial and time: "done" is one
   step after heating starts. *)
EXTENDS Naturals

VARIABLES
    lever,  \* "up" or "down"
    heat    \* TRUE while the element is on

vars == << lever, heat >>

TypeOK ==
    /\ lever \in {"up", "down"}
    /\ heat \in BOOLEAN

Init ==
    /\ lever = "up"
    /\ heat = FALSE

PushDown ==
    /\ lever = "up"
    /\ lever' = "down"
    /\ heat' = TRUE

Pop ==
    /\ lever = "down"
    /\ lever' = "up"
    /\ heat' = FALSE

Next ==
    \/ PushDown
    \/ Pop

Spec == Init /\ [][Next]_vars /\ WF_vars(Next)

\* Safety: the element is on only while the lever is down.
NoHeatWhenUp == heat => lever = "down"

\* Liveness: toast that goes down comes up again.
ToastPops == (lever = "down") ~> (lever = "up")

\* Witness: toasting, which needs a push.
Toasting == lever = "down" /\ heat
=============================================================================
