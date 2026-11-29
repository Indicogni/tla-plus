\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE Dispatcher ------------------------------
(* A support dispatcher with one technician. Open tickets wait until the
   technician is free; the dispatcher assigns one ticket at a time, and the
   technician closes it when the work is done.

   Design notes:
   - Assign is enabled whenever a ticket is open and the technician is free.
   - Close frees the technician, so the next open ticket can be assigned.
   - Idle covers the end of the day, when every ticket is closed. *)
EXTENDS Naturals, FiniteSets

CONSTANT Tickets    \* the cfg uses {"t1", "t2", "t3"}

VARIABLES
    status,     \* status[t] is "open", "assigned" or "closed"
    busy        \* TRUE while the technician is working on a ticket

vars == << status, busy >>

TypeOK ==
    /\ status \in [Tickets -> {"open", "assigned", "closed"}]
    /\ busy \in BOOLEAN

Init ==
    /\ status = [t \in Tickets |-> "open"]
    /\ busy = FALSE

Assign(t) ==
    /\ status[t] = "open"
    /\ ~busy
    /\ status' = [status EXCEPT ![t] = "assigned"]
    /\ busy' = TRUE

Close(t) ==
    /\ status[t] = "assigned"
    /\ status' = [status EXCEPT ![t] = "closed"]
    /\ busy' = FALSE

Idle ==
    /\ \A t \in Tickets : status[t] = "closed"
    /\ UNCHANGED vars

Next ==
    \/ \E t \in Tickets : Assign(t)
    \/ \E t \in Tickets : Close(t)
    \/ Idle

Spec == Init /\ [][Next]_vars

\* The technician works on at most one ticket at a time.
OneAtATime ==
    Cardinality({t \in Tickets : status[t] = "assigned"}) <= 1

\* busy is TRUE exactly when some ticket is assigned.
BusyMeansAssigned == busy <=> (\E t \in Tickets : status[t] = "assigned")

\* Added in review: the claim the message makes, as a temporal property.
EveryTicketAssigned ==
    \A t \in Tickets : (status[t] = "open") ~> (status[t] = "assigned")

\* Helpers for checking reachability.
AllClosed == \A t \in Tickets : status[t] = "closed"
Working == busy
=============================================================================
