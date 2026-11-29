\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCDeploySlot ----------------------------
(* A check on the answer to trace task 1, not a lesson model. The answer
   says that weak fairness on Take is too weak because the nightly build's
   Take is enabled only some of the time in the loop, and that strong
   fairness on Take is enough. *)
EXTENDS DeploySlot

\* Spec with one word changed: SF instead of WF on every Take.
SFSpec ==
    /\ Init
    /\ [][Next]_vars
    /\ \A a \in Agents : SF_vars(Take(a)) /\ WF_vars(Finish(a))

\* Strong fairness on the nightly build's Take only.
NightlySFSpec ==
    /\ Init
    /\ [][Next]_vars
    /\ SF_vars(Take("nightly"))
    /\ WF_vars(Take("hotfix"))
    /\ \A a \in Agents : WF_vars(Finish(a))

\* Witness: the nightly build got the slot.
NightlyDeploying == pc["nightly"] = "deploying"
=============================================================================
