\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE TypoWF --------------------------------
(* Weak fairness written by hand, with one operator short: <> on the right
   where the definition has []<>. As logic it is a weaker formula; TLC
   refuses to check it at all. *)
EXTENDS FairLock

TypoWF(act) == <>[](ENABLED <<act>>_vars) => <><<act>>_vars

TypoSpec ==
    /\ Spec
    /\ \A p \in Procs : TypoWF(Acquire(p))
    /\ \A p \in Procs : TypoWF(Release(p))
=============================================================================
