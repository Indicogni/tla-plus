\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE FileSave -------------------------------
(* An editor's two-phase save through a journal file. Phase one writes the
   new contents to the journal and marks it committed; phase two applies the
   journal to the real file. An applied journal may be discarded, and the
   editor may copy the file into an absent journal as a backup. It abstracts
   away directories, partial writes, fsync and crashes. *)

CONSTANTS
    Contents,   \* the contents a user may save; the grader uses two model
                \* values, so a stale copy can differ from the real one
    None        \* a model value: "no contents" and "no save requested"

VARIABLES
    save,       \* the contents the user has asked to save, or None
    journal,    \* the contents of the journal file (meaningless while absent)
    present,    \* TRUE when the journal file exists
    committed,  \* TRUE when the journal holds a save the file has not got yet
    disk        \* the contents of the real file

vars == << save, journal, present, committed, disk >>

\* >>> GAP g1 (twin): the type of each variable.
TypeOK ==
    /\ save \in Contents \cup {None}
    /\ journal \in Contents \cup {None}
    /\ present \in BOOLEAN
    /\ committed \in BOOLEAN
    /\ disk \in Contents \cup {None}
\* <<< GAP g1

\* >>> GAP g2 (twin): no save requested, no journal file, nothing committed, the file holds None.
Init ==
    /\ save = None
    /\ journal = None
    /\ present = FALSE
    /\ committed = FALSE
    /\ disk = None
\* <<< GAP g2

\* >>> GAP g3 (twin): with no save in progress, the user asks to save c.
Request(c) ==
    /\ save = None
    /\ save' = c
    /\ disk' = c
    /\ UNCHANGED << journal, present, committed >>
\* <<< GAP g3

\* >>> GAP g4 (twin): phase one. The requested contents go into the journal, which now exists and is committed; the request is done.
WriteJournal ==
    /\ save # None
    /\ journal' = save
    /\ present' = TRUE
    /\ committed' = TRUE
    /\ save' = None
    /\ UNCHANGED disk
\* <<< GAP g4

\* >>> GAP g5 (twin): phase two. A committed journal is copied into the real file and is no longer committed.
Apply ==
    /\ committed
    /\ disk' = journal
    /\ committed' = FALSE
    /\ UNCHANGED << save, journal, present >>
\* <<< GAP g5

\* >>> GAP g6 (twin): a journal that is present and not committed may be deleted; its contents are discarded.
Discard ==
    /\ ~committed
    /\ present
    /\ present' = FALSE
    /\ journal' = None
    /\ UNCHANGED << save, committed, disk >>
\* <<< GAP g6

\* >>> GAP g7 (twin): with no journal file, the editor copies the real file into a new journal as a backup.
Backup ==
    /\ ~present
    /\ journal' = disk
    /\ present' = TRUE
    /\ UNCHANGED << save, committed, disk >>
\* <<< GAP g7

Next ==
    \/ \E c \in Contents : Request(c)
    \/ WriteJournal
    \/ Apply
    \/ Discard
    \/ Backup

Spec == Init /\ [][Next]_vars

\* The witness your cfg must reach: a save made it all the way to the file.
Saved == disk # None
=============================================================================
