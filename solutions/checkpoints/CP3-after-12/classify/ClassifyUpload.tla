\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE ClassifyUpload -----------------------------
(* Evidence for classify item 2 of CP3: an upload in two steps refines the
   one-step intent in ClassifyFlag. Abstracted away: the bytes, the server,
   and failures. *)

VARIABLE pc \* "idle", "sending" or "stored"

Init == pc = "idle"

Start ==
    /\ pc = "idle"
    /\ pc' = "sending"

Finish ==
    /\ pc = "sending"
    /\ pc' = "stored"

Next == Start \/ Finish

Spec == Init /\ [][Next]_pc

\* The mapping: the file counts as stored once the upload has finished.
Intent == INSTANCE ClassifyFlag WITH stored <- (pc = "stored")

\* Item 2, word for word: a whole behavior spec, so a temporal formula.
Refines == Intent!Spec

\* Witness: the upload finished.
Uploaded == pc = "stored"
=============================================================================
