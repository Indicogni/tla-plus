\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE ShortExport ------------------------------
(* Evidence for transfer probe 1 of CP3. The same nightly job as
   CleanExport, with its guard off by one: it stops with a row still to
   copy. TLC reports the end as a deadlock too. Abstracted away: the rows'
   contents, failures, and time. *)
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
