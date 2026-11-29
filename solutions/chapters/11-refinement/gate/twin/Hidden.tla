\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for the gate 11 twin (two-phase file save). The engine copies
   this file to GateHidden.tla and checks it against the learner's spec. It
   extends the learner's Props module so that one witness can read the file
   off through the learner's mapping: a mapping that never moves cannot
   reach it. *)
EXTENDS FileSaveProps

\* @lesson 11-02
CleanJournalMatchesFile == (present /\ ~committed) => journal = disk

\* @lesson 11-04
CommittedJournalExists == committed => present

\* @lesson 11-02
SaveIsContents == save \in Contents \cup {None}

\* A backup that writes the journal but leaves present in its UNCHANGED list breaks
\* no invariant: the file just never appears. The requirement says it creates one.
\* @lesson 02-02
BackupCreates == [][Backup => present']_vars

\* @lesson 11-03
CommittedSeen == committed

\* @lesson 11-03
SavedSeen == disk # None

\* @lesson 11-04
DiscardedAfterApply == ~present /\ disk # None

\* @lesson 11-04
CleanJournal == present /\ ~committed /\ journal # None

\* @lesson 11-02
RefContentsSeen == Ref!HasContents
=============================================================================
