\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for gate 13's twin (shard ownership). The engine copies this
   file to GateHidden.tla and checks it against the learner's spec. *)
EXTENDS ShardOwner

\* @lesson 13-04
PlacementKnowsOwner == \A s \in Servers : serving[s] > 0 => owner = s

\* @lesson 13-04
ServingWithinLease == \A s \in Servers : serving[s] <= ticks

\* @lesson 13-03
FailedServersForget == \A s \in Servers : ~alive[s] => serving[s] = 0

\* @lesson 13-04
NoEarlyMove ==
    [][\A s \in Servers : (owner' = s /\ owner # s) => ticks = 0]_vars

\* @lesson 13-04
ExtendRefreshes ==
    [][\A s \in Servers : Extend(s) => serving'[s] = Span /\ ticks' = Span]_vars

\* @lesson 13-04
HandBackForgets == [][\A s \in Servers : HandBack(s) => owner' = Nobody]_vars

\* @lesson 13-01
NeverUnservedForGood == []<>(\E s \in Servers : serving[s] > 0)

\* @lesson 13-01
ExpiredUnderFailedOwner == owner \in Servers /\ ticks = 0 /\ ~alive[owner]

\* @lesson 13-01
ServedAfterFailureSeen == failures = MaxFailures /\ \E s \in Servers : alive[s] /\ serving[s] > 0

\* @lesson 13-04
FullSpanHeld == \E s \in Servers : serving[s] = Span /\ owner = s
=============================================================================
