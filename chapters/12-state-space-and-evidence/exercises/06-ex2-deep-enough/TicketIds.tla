\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE TicketIds -------------------------------
(* A help desk numbers its tickets from a small counter that wraps around.
   Opening a ticket takes the next number; closing one frees its number.
   Nothing stops the counter from handing out a number that is still in
   use. It abstracts away what the tickets say and who works on them. *)
EXTENDS Naturals, TLC

CONSTANTS
    MaxId,  \* how many numbers the counter has; the cfg uses 6
    Bound   \* the depth limit of the check: TLC explores states up to this
            \* level, counting the initial state as level 1

Ids == 0..(MaxId - 1)

VARIABLES
    next,   \* the number the next ticket gets
    open    \* open[i]: how many open tickets carry number i

vars == << next, open >>

TypeOK ==
    /\ next \in Ids
    /\ open \in [Ids -> Nat]

Init ==
    /\ next = 0
    /\ open = [i \in Ids |-> 0]

Open ==
    /\ open' = [open EXCEPT ![next] = @ + 1]
    /\ next' = (next + 1) % MaxId

Close(i) ==
    /\ open[i] > 0
    /\ open' = [open EXCEPT ![i] = @ - 1]
    /\ UNCHANGED next

Next ==
    \/ Open
    \/ \E i \in Ids : Close(i)

Spec == Init /\ [][Next]_vars

\* The requirement: no two open tickets share a number.
UniqueIds == \A i \in Ids : open[i] <= 1

\* A bounded check, the way a bounded tool works: only behaviors of at most
\* Bound states. TLC still checks the invariants in the states one step
\* past the bound; it does not explore beyond them.
Shallow == TLCGet("level") <= Bound

\* Witness: two tickets open at once.
TwoOpen == open[0] = 1 /\ open[1] = 1
=============================================================================
