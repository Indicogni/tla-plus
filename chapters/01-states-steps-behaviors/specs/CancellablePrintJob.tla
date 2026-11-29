\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE CancellablePrintJob --------------------------
(* PrintJob plus a Cancel button that works while the job waits in the
   queue or sits jammed. It is the model a learner builds in the 01-03 Core
   task. Everything else is the same as PrintJob. *)

VARIABLE
    status  \* "queued", "printing", "jammed", "done" or "cancelled"

vars == << status >>

TypeOK == status \in {"queued", "printing", "jammed", "done", "cancelled"}

Init == status = "queued"

Start ==
    /\ status = "queued"
    /\ status' = "printing"

Finish ==
    /\ status = "printing"
    /\ status' = "done"

Jam ==
    /\ status = "printing"
    /\ status' = "jammed"

Clear ==
    /\ status = "jammed"
    /\ status' = "queued"

\* The new action. A job that is printing cannot be cancelled.
Cancel ==
    /\ status \in {"queued", "jammed"}
    /\ status' = "cancelled"

Next ==
    \/ Start
    \/ Finish
    \/ Jam
    \/ Clear
    \/ Cancel

Spec == Init /\ [][Next]_vars

\* Witnesses: both final states are reachable. The cfg's coverage check
\* makes sure Jam and Clear fire as well.
Cancelled == status = "cancelled"
Done == status = "done"
=============================================================================
