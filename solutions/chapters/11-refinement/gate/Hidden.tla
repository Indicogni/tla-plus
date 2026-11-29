\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for gate 11 (cached register). The engine copies this file to
   GateHidden.tla and checks it against the learner's spec. It extends the
   learner's Props module so that one witness can read the register off
   through the learner's mapping: a mapping that never moves cannot reach
   it. *)
EXTENDS CachedRegisterProps

\* @lesson 11-02
CleanMatchesMemory == (valid /\ ~dirty) => line = mem

\* @lesson 11-04
DirtyLineIsValid == dirty => valid

\* @lesson 11-02
RequestIsAValue == req \in Vals \cup {None}

\* A fill that loads the line but leaves valid in its UNCHANGED list breaks no
\* invariant: the line just stays unusable. The requirement says it becomes valid.
\* @lesson 02-02
FillMakesValid == [][Fill => valid']_vars

\* @lesson 11-03
DirtySeen == dirty

\* @lesson 11-03
WrittenBackSeen == mem # None

\* @lesson 11-04
EvictedAfterWriteBack == ~valid /\ mem # None

\* @lesson 11-04
ValidCleanLine == valid /\ ~dirty /\ line # None

\* @lesson 11-02
RefStoredSeen == Ref!Stored
=============================================================================
