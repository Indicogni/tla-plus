\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE MCCautiousRouter -------------------------
(* A cautious teammate's router: every message is labelled untrusted, the
   user's own request included. Notes copy their source's label, as in
   TaintRouting, so every command now waits for a human. NoUntrustedExec
   still holds; what breaks is the product, and EveryRunApproved shows it:
   no command runs without approval, the user's included. *)
EXTENDS TaintRouting

CautiousRequest == [UserRequest EXCEPT !.label = "untrusted"]

CautiousInit ==
    /\ context = {CautiousRequest}
    /\ proposal = {}
    /\ executed = {}

CautiousSpec == CautiousInit /\ [][Next]_vars

\* No state of this design matches the witness UserCommandRan.
EveryRunApproved == \A c \in executed : c.approved
=============================================================================
