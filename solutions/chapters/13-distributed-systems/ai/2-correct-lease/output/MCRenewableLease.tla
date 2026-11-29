\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCRenewableLease ---------------------------
(* Course-written evidence for ANSWER.md, not AI output. The claims the
   answer makes are checked here. The guard is load-bearing: with no guard,
   or with more lag than it covers, Exclusive fails. The reason several of
   Renew's guards survive mutation: while a client may act, the service
   names it as owner and has at least as many ticks left as the client. And
   without Grant, the item's own cfg reports a deadlock. *)
EXTENDS RenewableLease

\* While a client may act, the service agrees and has at least as long left.
LocalWithinService ==
    \A c \in Clients : localTicks[c] > 0 => (owner = c /\ localTicks[c] <= srvTicks)

\* The mutation report's "disjunct 1 of Next dropped": no Grant.
NoGrantNext ==
    \/ \E c \in Clients : Renew(c)
    \/ Tick
    \/ LagTick
    \/ \E c \in Clients : Drop(c)

NoGrantSpec == Init /\ [][NoGrantNext]_vars
=============================================================================
