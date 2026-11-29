\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE ClassifyFlag ------------------------------
(* Evidence for classify item 2 of CP3: the intent of an upload, one step
   long. The file is either stored or not. *)

VARIABLE stored \* TRUE once the file is stored

Init == stored = FALSE

Store ==
    /\ stored = FALSE
    /\ stored' = TRUE

Spec == Init /\ [][Store]_stored

\* Item 2's second question: the same intent, promising the file is stored.
LiveSpec == Spec /\ WF_stored(Store)
=============================================================================
