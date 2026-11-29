\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE ExportA --------------------------------
(* Evidence for transfer probe 1 of CP3. A nightly job copies Rows rows from
   a database to a file, one row per step. Its guard is off by one: it
   stops with a row still to copy, and TLC reports the end as a deadlock.
   Abstracted away: the rows' contents, failures, and time. *)
EXTENDS Naturals

CONSTANT Rows \* the cfgs use 3: enough rows to tell "all" from "all but one"

VARIABLE copied \* rows copied so far

TypeOK == copied \in 0..Rows

Init == copied = 0

Copy ==
    /\ copied < Rows - 1
    /\ copied' = copied + 1

Spec == Init /\ [][Copy]_copied
FairSpec == Spec /\ WF_copied(Copy)

AllCopied == copied = Rows
EventuallyAllCopied == <>AllCopied
=============================================================================
