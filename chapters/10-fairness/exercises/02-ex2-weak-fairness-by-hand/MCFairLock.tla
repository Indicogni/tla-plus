\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCFairLock ------------------------------
(* Weak fairness, written out by hand. HandWF(act) must mean exactly what
   WF_vars(act) means: the two cfgs check that HandSpec and WFSpec allow the
   same behaviors of FairLock, one direction each. *)
EXTENDS FairLock

\* >>> GAP g1 (core): weak fairness of act, from ENABLED, <<act>>_vars, [] and <>. Do not use WF_ or SF_.
HandWF(act) == []TRUE                        \* GAP
\* <<< GAP g1

HandSpec ==
    /\ Spec
    /\ \A p \in Procs : HandWF(Acquire(p))
    /\ \A p \in Procs : HandWF(Release(p))
=============================================================================
