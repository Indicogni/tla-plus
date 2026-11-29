\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE CleanExport ------------------------------
(* Evidence for transfer probe 1 of CP3. A nightly job copies Rows rows from
   a database to a file, one row per step, and stops when every row is
   copied. Next has no disjunct for "finished", so TLC reports the end as a
   deadlock. Abstracted away: the rows' contents, failures, and time. *)
EXTENDS Naturals

CONSTANT Rows \* the cfgs use 3: enough rows to tell "all" from "all but one"

VARIABLE copied \* rows copied so far

TypeOK == copied \in 0..Rows

Init == copied = 0

Copy ==
    /\ copied < Rows
    /\ copied' = copied + 1

Spec == Init /\ [][Copy]_copied
FairSpec == Spec /\ WF_copied(Copy)

AllCopied == copied = Rows
EventuallyAllCopied == <>AllCopied
=============================================================================
