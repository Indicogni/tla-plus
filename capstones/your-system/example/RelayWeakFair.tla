\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE RelayWeakFair -------------------------------
(* Why Relay's receives need strong fairness: the same spec with weak fairness
   everywhere. The network may drop each copy before it is received, so a
   receive is enabled only now and then, and weak fairness never forces it. *)
EXTENDS RelayProps

WeakFairness ==
    /\ \A e \in Events : WF_vars(Send(e))
    /\ \A e \in Events : WF_vars(Apply(e))
    /\ \A e \in Events : WF_vars(Reack(e))
    /\ \A e \in Events : WF_vars(Confirm(e))

WeakFairSpec == Spec /\ WeakFairness
==================================================================================
