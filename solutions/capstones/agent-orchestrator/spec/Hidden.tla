\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for the agent-orchestrator capstone. The engine copies this
   file to GateHidden.tla and checks it against the learner's spec. Every
   check restates a sentence of BRIEF.md. *)
EXTENDS Orchestrator

\* @lesson 16-03
NoDoubleDeploy == \A t \in Tasks : effects[t] <= 1

\* @lesson 16-02
NoDeployWithoutApproval == \A t \in Tasks : effects[t] > 0 => t \in approved

\* @lesson 16-02
BudgetKept == spent <= Budget

\* @lesson 16-03
CancelledNeverDeployed == \A t \in Tasks : status[t] = "cancelled" => effects[t] = 0

\* @lesson 16-03
DoneMeansDeployed == \A t \in Tasks : status[t] = "done" => effects[t] = 1

\* @lesson 16-05
OwnerMatchesStatus == \A t \in Tasks : (owner[t] # NoWorker) <=> (status[t] = "working")

\* @lesson 16-05
OneTaskPerWorker == \A t, u \in Tasks : t # u /\ owner[t] # NoWorker => owner[t] # owner[u]

\* @lesson 08-05
KeyWrittenOnce == [][\A t \in Tasks : key[t] # 0 => key'[t] = key[t]]_vars

\* @lesson 10-05
CancelForAReason ==
    [][\A t \in Tasks : status[t] # "cancelled" /\ status'[t] = "cancelled"
                          => t \notin approved \/ spent >= Budget]_vars

\* @lesson 10-05
EventuallySettled == \A t \in Tasks : <>(status[t] \in {"done", "cancelled"})

\* @lesson 08-05
RepeatKeyInFlight == \E t \in Tasks : status[t] = "done" /\ << t, key[t] >> \in wire

\* @lesson 16-05
FinishedAfterCrash == crashes = MaxCrashes /\ \A t \in Tasks : status[t] = "done"

\* @lesson 16-02
BudgetRanOut == spent = Budget /\ \E t \in Tasks : status[t] = "cancelled" /\ t \in approved

\* @lesson 16-02
NeverApprovedCancelled == \E t \in Tasks : status[t] = "cancelled" /\ t \notin approved
=============================================================================
