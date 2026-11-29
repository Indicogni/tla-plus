\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCSeatReserve ----------------------------
(* The course's own check of your Recheck. It glues the second check to the
   booking: a client may run its second check only while no other client
   stands between its own second check and its booking. With that glue, a
   correct Recheck never overbooks, and a client who loses the race is turned
   away late. Leave this file as it is. *)
EXTENDS SeatReserve

GluedRecheck(c) ==
    /\ \A d \in Clients : pc[d] # "book"
    /\ Recheck(c)

GluedNext ==
    \/ \E c \in Clients :
        \/ Check(c)
        \/ GluedRecheck(c)
        \/ Book(c)
    \/ Finished

GluedSpec == Init /\ [][GluedNext]_vars
=============================================================================
