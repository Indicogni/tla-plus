\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE FileSaveProps ----------------------------
(* Your property and your refinement mapping for the file-save twin. The
   grader checks Safety on your spec, on the reference spec and on every
   mutant, and checks Ref!Spec on your spec. *)
EXTENDS FileSave

\* >>> GAP g1 (twin): the journal never holds a stale copy, and a committed save is never thrown away. State it over present, committed, journal and disk.
Safety ==
    /\ (present /\ ~committed) => journal = disk
    /\ committed => present
\* <<< GAP g1

\* >>> GAP g2 (twin): the mapping. Which contents does the atomic file hold, read off the save's variables? (save keeps its name and needs no substitution.)
Ref == INSTANCE GateRef WITH file <- IF committed THEN journal ELSE disk
\* <<< GAP g2
=============================================================================
