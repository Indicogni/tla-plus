\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for gate 12 (lock service). The engine copies this file to
   GateHidden.tla and checks it against the learner's spec, starting from
   HiddenInit: every typed state where the learner's Safety holds.

   The grading spec and bound are defined here, from the learner's Safety,
   and not taken from the learner's LockServiceProps, where the learner (or
   the learner's assistant) could edit them. GraderUntouched and
   GradeSpecUntouched check that the learner's copies, which step 6 uses,
   still say the same thing. *)
EXTENDS LockService

L == INSTANCE LockServiceProps

Safety == L!Safety

\* Every state with the right types, no events yet, and Safety true. The
\* comparisons below use these names, not GradeInit and GradeBound: run with
\* -coverage, the pinned TLC failed to evaluate a local operator compared
\* with an instance operator of the same name.
HiddenInit ==
    /\ pc \in [Nodes -> {"idle", "waiting", "holding"}]
    /\ server \in Nodes \cup {Free}
    /\ net \in SUBSET Messages
    /\ events = 0
    /\ Safety

HiddenBound == events <= 1

\* The names Hidden.cfg uses, here bound to the grader's own definitions.
GradeSpec == HiddenInit /\ [][Next]_vars

GradeBound == HiddenBound

\* The supplied GradeInit and GradeBound in LockServiceProps must be left
\* as they were: step 6 runs the learner's Safety against them.
GraderUntouched ==
    /\ L!GradeInit <=> HiddenInit
    /\ L!GradeBound <=> HiddenBound

\* The same for GradeSpec: every behavior of the grader's spec must be a
\* behavior of the learner's copy.
GradeSpecUntouched == L!GradeSpec

\* Safety must imply the owner's requirement in every state it allows.
\* @lesson 12-05
SafetyImpliesOneHolder == OneHolder

\* Safety must survive one step from every state it allows.
\* @lesson 12-05
Inductive == Safety

\* Safety must allow the initial state, or an inductive Safety says nothing
\* about the system.
\* @lesson 12-05
StartIsSafe == /\ pc = [n \in Nodes |-> "idle"]
               /\ server = Free
               /\ net = {}

\* Safety must allow the states the protocol really reaches: a grant on its
\* way, a lock held while others wait, a release on its way.
\* @lesson 12-05
GrantInFlightIsSafe == \E n \in Nodes : GrantMsg(n) \in net /\ pc[n] = "waiting"

\* @lesson 12-05
HoldingIsSafe == HeldWhileOthersWait

\* @lesson 12-05
ReleaseInFlightIsSafe == \E n \in Nodes : ReleaseMsg(n) \in net /\ pc[n] = "waiting"
=============================================================================
