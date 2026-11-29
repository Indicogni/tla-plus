\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE DeploySlot ------------------------------
(* Two build agents share one deploy slot: only one may deploy at a time.
   An agent queues for the slot, takes it when it is free, deploys, and
   gives it back. Abstracted away: what is deployed, how long it takes,
   failures, and every agent beyond these two. *)

Agents == {"nightly", "hotfix"}

VARIABLES
    pc,     \* each agent: "idle", "queued" or "deploying"
    slot    \* the agent holding the deploy slot, or "none"

vars == << pc, slot >>

TypeOK ==
    /\ pc \in [Agents -> {"idle", "queued", "deploying"}]
    /\ slot \in Agents \cup {"none"}

Init ==
    /\ pc = [a \in Agents |-> "idle"]
    /\ slot = "none"

\* New work arrives for agent a. Nobody promises that it ever does.
Queue(a) ==
    /\ pc[a] = "idle"
    /\ pc' = [pc EXCEPT ![a] = "queued"]
    /\ UNCHANGED slot

Take(a) ==
    /\ pc[a] = "queued"
    /\ slot = "none"
    /\ pc' = [pc EXCEPT ![a] = "deploying"]
    /\ slot' = a

Finish(a) ==
    /\ pc[a] = "deploying"
    /\ pc' = [pc EXCEPT ![a] = "idle"]
    /\ slot' = "none"

Next == \E a \in Agents : Queue(a) \/ Take(a) \/ Finish(a)

\* The scheduler is fair to every Take and every Finish.
Spec ==
    /\ Init
    /\ [][Next]_vars
    /\ \A a \in Agents : WF_vars(Take(a)) /\ WF_vars(Finish(a))

\* Safety: one deploy at a time.
OneAtATime == \A a \in Agents : pc[a] = "deploying" => slot = a

\* Liveness: a queued nightly build gets to deploy sooner or later.
NightlyDeploys == (pc["nightly"] = "queued") ~> (pc["nightly"] = "deploying")

\* Witness for the safety cfg: both agents have work, queued or deploying.
BothBusy == \A a \in Agents : pc[a] # "idle"
=============================================================================
