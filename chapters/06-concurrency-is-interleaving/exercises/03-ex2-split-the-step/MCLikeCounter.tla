\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCLikeCounter ----------------------------
(* The course's own check of your Read and Write. A server may read only
   while no other server stands between its read and its write, so the two
   increments cannot overlap. Then every like must be counted, and the
   counter must move only when a server writes. A split that loses likes
   even here does not compute "plus one", and a read that changes the
   counter is not a read. Leave this file as it is. *)
EXTENDS LikeCounter

OneAtATimeRead(s) ==
    /\ \A q \in Servers : pc[q] # "write"
    /\ Read(s)

OneAtATimeNext ==
    \/ \E s \in Servers :
        \/ OneAtATimeRead(s)
        \/ Write(s)
    \/ Finished

OneAtATimeSpec == Init /\ [][OneAtATimeNext]_vars

\* With one increment at a time, the counter shows exactly the likes of the
\* servers that have finished their write: a read counts nothing, and each
\* write counts one.
CountMatchesDone == count = Cardinality({s \in Servers : pc[s] = "done"})
=============================================================================
