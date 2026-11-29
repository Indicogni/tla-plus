\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for the gate 12 twin (primary handoff). The engine copies
   this file to GateHidden.tla and checks it against the learner's spec,
   starting from HiddenInit: every typed state where the learner's Safety
   holds.

   The grading spec and bound are defined here, from the learner's Safety,
   and not taken from the learner's PrimaryHandoffProps, where the learner
   (or the learner's assistant) could edit them. GraderUntouched and
   GradeSpecUntouched check that the learner's copies, which step 6 uses,
   still say the same thing. *)
EXTENDS PrimaryHandoff

L == INSTANCE PrimaryHandoffProps

Safety == L!Safety

\* Every state with the right types, no changes yet, and Safety true. The
\* comparisons below use these names, not GradeInit and GradeBound: run with
\* -coverage, the pinned TLC failed to evaluate a local operator compared
\* with an instance operator of the same name.
HiddenInit ==
    /\ role \in [Replicas -> {"backup", "candidate", "primary"}]
    /\ directory \in Replicas
    /\ net \in SUBSET Messages
    /\ changes = 0
    /\ Safety

HiddenBound == changes <= 1

\* The names Hidden.cfg uses, here bound to the grader's own definitions.
GradeSpec == HiddenInit /\ [][Next]_vars

GradeBound == HiddenBound

\* The supplied GradeInit and GradeBound in PrimaryHandoffProps must be left
\* as they were: step 6 runs the learner's Safety against them.
GraderUntouched ==
    /\ L!GradeInit <=> HiddenInit
    /\ L!GradeBound <=> HiddenBound

\* The same for GradeSpec: every behavior of the grader's spec must be a
\* behavior of the learner's copy.
GradeSpecUntouched == L!GradeSpec

\* Safety must survive one step from every state it allows.
\* @lesson 12-05
Inductive == Safety

\* Safety must imply the operator's requirement in every state it allows.
\* @lesson 12-05
SafetyImpliesOnePrimary == OnePrimary

\* Safety must allow the initial states, or an inductive Safety says
\* nothing about the system.
\* @lesson 12-05
StartIsSafe == \E r \in Replicas : /\ role = [s \in Replicas |-> IF s = r THEN "primary" ELSE "backup"]
                                   /\ directory = r
                                   /\ net = {}

\* Safety must allow the states the protocol really reaches.
\* @lesson 12-05
HandoffIsSafe == HandoffWithRival

\* @lesson 12-05
PrimaryAmongCandidatesIsSafe ==
    \E r \in Replicas : /\ role[r] = "primary"
                        /\ \A s \in Replicas \ {r} : role[s] = "candidate"
=============================================================================
