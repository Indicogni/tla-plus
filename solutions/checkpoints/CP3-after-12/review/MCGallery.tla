\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCGallery ------------------------------
(* A check on the review answer, not a lesson model. The answer makes these
   claims beyond the solution's own cfgs: the teammate's lost update also
   drives the count below zero; a conditional write without Reread
   deadlocks; admitting against the current count, ignoring the stored
   read, is also a fix; a lock round the whole check passes the
   invariants only by making BothChecking unreachable; and the exit race,
   which needs one gate, survives both the constraint and the lock. It
   also shows what a state constraint does with the states it excludes. *)
EXTENDS Gallery

\* The teammate's Admit: it writes back the count the gate read, whatever
\* has happened since.
RacyAdmit(g) ==
    /\ gate[g] = "checking"
    /\ seen[g] < Max
    /\ count' = seen[g] + 1
    /\ inside' = inside + 1
    /\ gate' = [gate EXCEPT ![g] = "idle"]
    /\ UNCHANGED seen

RacyNext ==
    \/ \E g \in Gates : Arrive(g) \/ RacyAdmit(g) \/ TurnAway(g)
    \/ Leave

RacySpec == Init /\ [][RacyNext]_vars

\* A fix that does not count: the teammate's spec with a lock round the
\* whole check. A visitor steps up to a gate only while both are idle.
LockedArrive(g) ==
    /\ \A h \in Gates : gate[h] = "idle"
    /\ Arrive(g)

LockedNext ==
    \/ \E g \in Gates : LockedArrive(g) \/ RacyAdmit(g) \/ TurnAway(g)
    \/ Leave

LockedSpec == Init /\ [][LockedNext]_vars

\* The half fix: Admit is a conditional write, but a gate whose read went
\* stale has no way to read again.
StaleNext ==
    \/ \E g \in Gates : Arrive(g) \/ Admit(g) \/ TurnAway(g)
    \/ Leave

StaleSpec == Init /\ [][StaleNext]_vars

\* The other fix: decide and write in one step, against the count as it is.
DirectAdmit(g) ==
    /\ gate[g] = "checking"
    /\ count < Max
    /\ count' = count + 1
    /\ inside' = inside + 1
    /\ gate' = [gate EXCEPT ![g] = "idle"]
    /\ UNCHANGED seen

DirectTurnAway(g) ==
    /\ gate[g] = "checking"
    /\ count = Max
    /\ gate' = [gate EXCEPT ![g] = "idle"]
    /\ UNCHANGED << count, inside, seen >>

DirectNext ==
    \/ \E g \in Gates : Arrive(g) \/ DirectAdmit(g) \/ DirectTurnAway(g)
    \/ Leave

DirectSpec == Init /\ [][DirectNext]_vars

\* Full, which reads the count, means the room is full. For
\* MCGallery.drift.cfg and MCGallery.lockdrift.cfg: the exit races a gate
\* with only one gate checking, so the count runs ahead of the room.
FullMeansFull == Full => inside = Max

\* For MCGallery.constraint.cfg, where TLC checks the invariants on a state
\* that fails the state constraint, though it explores nothing from it; and
\* for MCGallery.locked.cfg, where it holds in every state.
NotBothChecking == ~BothChecking
=============================================================================
