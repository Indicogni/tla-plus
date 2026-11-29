\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCTaintRouting ---------------------------
(* The course's check of your NoteLabel. The real harness cannot read a
   message's origin, so the label it gives a note must not depend on it:
   giving a message the other origin must not change its note's label. An
   answer that reads m.origin meets every goal in TaintRouting.cfg, because
   the inputs' labels are honest; it fails here. Leave this file as it is. *)
EXTENDS TaintRouting

OtherOrigin(m) == [m EXCEPT !.origin = IF m.origin = "web" THEN "user" ELSE "web"]

LabelIgnoresOrigin == \A m \in context : NoteLabel(m) = NoteLabel(OtherOrigin(m))
=============================================================================
