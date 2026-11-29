\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE Doorbell -------------------------------
(* A doorbell with a chime. Pressing the button starts the chime unless it is
   already ringing; the chime then stops by itself. *)

VARIABLE chime  \* "quiet" or "ringing"

vars == << chime >>

Init == chime = "quiet"

Press ==
    /\ chime != "ringing"
    /\ chime' = "ringing"

Fade ==
    /\ chime = "ringing"
    /\ chime' = "quiet"

Next == Press \/ Fade

Spec == Init /\ [][Next]_vars

TypeOK == chime \in {"quiet", "ringing"}

Ringing == chime = "ringing"
=============================================================================
