\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCWeakHandle ------------------------------
(* The reference spec with weak fairness on Handle in place of strong: the
   question is whether the weaker, cheaper-sounding assumption is enough. *)
EXTENDS PaidWebhookProps

WeakSpec ==
    /\ Spec
    /\ \A o \in Orders : WF_vars(Retry(o))
    /\ \A o \in Orders : WF_vars(Handle(o))
=============================================================================
