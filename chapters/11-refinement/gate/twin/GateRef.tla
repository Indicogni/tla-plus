\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE GateRef --------------------------------
(* The atomic file that the twin's two-phase save must implement. A user asks
   to save new contents, and the save happens all at once, in one step. This
   file is supplied: do not change it. *)

CONSTANTS
    Contents,   \* the contents a user may save; the grader uses two model values
    None        \* a model value: "no contents" and "no save requested"

VARIABLES
    file,   \* the file's contents
    save    \* the contents a user has asked to save, or None

vars == << file, save >>

Init ==
    /\ file = None
    /\ save = None

Request(c) ==
    /\ save = None
    /\ save' = c
    /\ UNCHANGED file

Commit ==
    /\ save # None
    /\ file' = save
    /\ save' = None

Next ==
    \/ \E c \in Contents : Request(c)
    \/ Commit

Spec == Init /\ [][Next]_vars

\* Witness on the file: it holds saved contents.
HasContents == file # None
=============================================================================
