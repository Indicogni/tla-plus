\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE GateRef -------------------------------
(* The task ledger: what the orchestrator looks like from the business side.
   Each task is open, then approved, then deployed once and done; or it is
   cancelled without ever deploying. No workers, keys, budget, network or
   crashes. Your Orchestrator should refine this spec: map its variables
   onto ledger and deploys in OrchestratorProps.tla as

       Ref == INSTANCE GateRef WITH ledger <- ..., deploys <- ...

   Supplied by the capstone. Do not edit it. *)
EXTENDS Naturals

CONSTANTS Tasks     \* the same tasks as Orchestrator

VARIABLES
    ledger,     \* ledger[t]: "open", "approved", "done" or "cancelled"
    deploys     \* deploys[t]: how many times t's side effect happened

refVars == << ledger, deploys >>

TypeOK ==
    /\ ledger \in [Tasks -> {"open", "approved", "done", "cancelled"}]
    /\ deploys \in [Tasks -> Nat]

Init ==
    /\ ledger = [t \in Tasks |-> "open"]
    /\ deploys = [t \in Tasks |-> 0]

ApproveTask(t) ==
    /\ ledger[t] = "open"
    /\ ledger' = [ledger EXCEPT ![t] = "approved"]
    /\ UNCHANGED deploys

DeployTask(t) ==
    /\ ledger[t] = "approved"
    /\ deploys[t] = 0
    /\ deploys' = [deploys EXCEPT ![t] = 1]
    /\ UNCHANGED ledger

FinishTask(t) ==
    /\ ledger[t] = "approved"
    /\ deploys[t] = 1
    /\ ledger' = [ledger EXCEPT ![t] = "done"]
    /\ UNCHANGED deploys

CancelTask(t) ==
    /\ ledger[t] \in {"open", "approved"}
    /\ deploys[t] = 0
    /\ ledger' = [ledger EXCEPT ![t] = "cancelled"]
    /\ UNCHANGED deploys

Next ==
    \/ \E t \in Tasks : ApproveTask(t)
    \/ \E t \in Tasks : DeployTask(t)
    \/ \E t \in Tasks : FinishTask(t)
    \/ \E t \in Tasks : CancelTask(t)

Spec == Init /\ [][Next]_refVars
=============================================================================
