\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE Doorbell -------------------------------
(* A doorbell and a front door. A visitor rings; someone opens the door, which
   stops the ringing; later the door is shut again and another visitor may
   come. The module has two specs: Spec says what may happen, FairSpec adds
   that somebody does answer a ringing bell. It abstracts away who rings and
   who answers. *)
EXTENDS Naturals

VARIABLES
    ringing,    \* TRUE while the bell rings
    door        \* "shut" or "open"

vars == << ringing, door >>

TypeOK ==
    /\ ringing \in BOOLEAN
    /\ door \in {"shut", "open"}

Init ==
    /\ ringing = FALSE
    /\ door = "shut"

Ring ==
    /\ ~ringing
    /\ door = "shut"
    /\ ringing' = TRUE
    /\ UNCHANGED door

Answer ==
    /\ ringing
    /\ door' = "open"
    /\ ringing' = FALSE

Shut ==
    /\ door = "open"
    /\ door' = "shut"
    /\ UNCHANGED ringing

Next ==
    \/ Ring
    \/ Answer
    \/ Shut

\* What may happen. Nothing forces any step: the house may ignore the bell.
Spec == Init /\ [][Next]_vars

\* What does happen in a house where somebody is home.
FairSpec == Spec /\ WF_vars(Answer)

\* >>> GAP g1 (warm-up): every ring is followed, sooner or later, by an open door.
RingAnswered == TRUE                         \* GAP
\* <<< GAP g1

\* Witness: someone has opened the door.
DoorOpen == door = "open"
=============================================================================
