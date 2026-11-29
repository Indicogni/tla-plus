\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE PrintJob -------------------------------
(* One job on a printer that jams. The job waits in the queue, prints, and
   either finishes or jams; clearing a jam puts it back in the queue. Once it
   is done, nothing more can happen to it. It abstracts away pages, paper,
   other jobs and time. This is the TLA+ twin of the builder model
   labs/models/state-graph/PrintJob.json. *)

VARIABLE
    status  \* "queued", "printing", "jammed" or "done"

vars == << status >>

TypeOK == status \in {"queued", "printing", "jammed", "done"}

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

\* Someone pulls out the crumpled paper and the job goes back in the queue.
Clear ==
    /\ status = "jammed"
    /\ status' = "queued"

\* No action starts from "done": a finished job stays finished.
Next ==
    \/ Start
    \/ Finish
    \/ Jam
    \/ Clear

Spec == Init /\ [][Next]_vars

\* Witnesses: the job finished, and the job jammed.
Done == status = "done"
Jammed == status = "jammed"
=============================================================================
