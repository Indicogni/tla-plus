\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCFlakyLink ----------------------------
(* The course's own check of EventuallyDelivered. Its network may lose every
   copy, forever: the same link with no bound on losses. It still counts
   its losses, up to MaxLosses, and then keeps losing without counting.
   The client retries and retries and never gets through, so a property
   that says the request gets through must fail here. A property that is
   satisfied once the counter reaches MaxLosses does not. Leave this file
   as it is. *)
EXTENDS FlakyLink

EndlessLose ==
    /\ inflight
    /\ inflight' = FALSE
    /\ losses' = IF losses < MaxLosses THEN losses + 1 ELSE losses
    /\ UNCHANGED delivered

EndlessNext ==
    \/ Send
    \/ EndlessLose
    \/ Deliver
    \/ Finished

EndlessSpec == Init /\ [][EndlessNext]_vars /\ WF_vars(EndlessNext)
=============================================================================
