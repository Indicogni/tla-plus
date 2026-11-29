\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE PetersonInductive ---------------------------
(* Peterson's mutual exclusion for two processes, written by hand with a
   program counter. A process raises its flag, yields the turn to the
   other, waits until the other is not interested or the turn comes back,
   and enters its critical section. It abstracts away what happens inside
   the critical section, and treats each step as atomic, including Enter's
   reads of the other's flag and the turn. The @type comments are for
   Apalache (12-05, 12-06); TLC treats them as comments. *)

\* The two processes, as strings, so that the module needs no constants.
Procs == {"p1", "p2"}

Other(p) == IF p = "p1" THEN "p2" ELSE "p1"

VARIABLES
    \* @type: Str -> Str;
    pc,     \* pc[p]: "idle", "flagged", "waiting" or "critical"
    \* @type: Str -> Bool;
    flag,   \* flag[p]: p wants to enter
    \* @type: Str;
    turn    \* who may enter if both want to: the one that did not yield last

vars == << pc, flag, turn >>

TypeOK ==
    /\ pc \in [Procs -> {"idle", "flagged", "waiting", "critical"}]
    /\ flag \in [Procs -> BOOLEAN]
    /\ turn \in Procs

Init ==
    /\ pc = [p \in Procs |-> "idle"]
    /\ flag = [p \in Procs |-> FALSE]
    /\ turn = "p1"

RaiseFlag(p) ==
    /\ pc[p] = "idle"
    /\ flag' = [flag EXCEPT ![p] = TRUE]
    /\ pc' = [pc EXCEPT ![p] = "flagged"]
    /\ UNCHANGED turn

YieldTurn(p) ==
    /\ pc[p] = "flagged"
    /\ turn' = Other(p)
    /\ pc' = [pc EXCEPT ![p] = "waiting"]
    /\ UNCHANGED flag

Enter(p) ==
    /\ pc[p] = "waiting"
    /\ ~flag[Other(p)] \/ turn = p
    /\ pc' = [pc EXCEPT ![p] = "critical"]
    /\ UNCHANGED << flag, turn >>

Leave(p) ==
    /\ pc[p] = "critical"
    /\ flag' = [flag EXCEPT ![p] = FALSE]
    /\ pc' = [pc EXCEPT ![p] = "idle"]
    /\ UNCHANGED turn

Next ==
    \/ \E p \in Procs : RaiseFlag(p)
    \/ \E p \in Procs : YieldTurn(p)
    \/ \E p \in Procs : Enter(p)
    \/ \E p \in Procs : Leave(p)

Spec == Init /\ [][Next]_vars

\* The requirement.
MutualExclusion == ~(pc["p1"] = "critical" /\ pc["p2"] = "critical")

\* Two facts about every reachable state that MutualExclusion leaves out.
\* A flag is up exactly when its process has left "idle".
FlagsHonest == \A p \in Procs : flag[p] = (pc[p] # "idle")

\* If one process is critical while the other waits, the turn is the
\* critical one's: it either entered on its turn, or the other yielded later.
TurnDecides ==
    \A p \in Procs : (pc[p] = "critical" /\ pc[Other(p)] = "waiting") => turn = p

\* The strengthened invariant: true initially, kept by every step, and it
\* implies MutualExclusion.
Inv == MutualExclusion /\ FlagsHonest /\ TurnDecides

\* For Apalache's one-step check: every state that satisfies the types and Inv.
IndInv == TypeOK /\ Inv

\* Witness: both processes want in, and one is in.
Contended == \E p \in Procs : pc[p] = "critical" /\ pc[Other(p)] = "waiting"
=============================================================================
