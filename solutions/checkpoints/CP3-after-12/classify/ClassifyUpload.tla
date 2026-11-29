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

\* Item 2's second question: the intent with its fairness, checked on the
\* upload's Spec, which has none, and on a Spec with fairness of its own.
RefinesLive == Intent!LiveSpec
FairSpec == Spec /\ WF_pc(Next)

\* Witness: the upload finished.
Uploaded == pc = "stored"
=============================================================================
