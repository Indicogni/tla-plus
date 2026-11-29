\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for gate 13 (leader lease). The engine copies this file to
   GateHidden.tla and checks it against the learner's spec. *)
EXTENDS LeaderLease

\* @lesson 13-04
ServiceKnowsLeader == \A n \in Nodes : belief[n] > 0 => holder = n

\* @lesson 13-04
CopyWithinLease == \A n \in Nodes : belief[n] <= left

\* @lesson 13-03
CrashedNodesForget == \A n \in Nodes : ~up[n] => belief[n] = 0

\* @lesson 13-04
NoEarlyTakeover ==
    [][\A n \in Nodes : (holder' = n /\ holder # n) => left = 0]_vars

\* @lesson 13-04
RenewRefreshes ==
    [][\A n \in Nodes : Renew(n) => belief'[n] = Duration /\ left' = Duration]_vars

\* @lesson 13-04
ReleaseForgets == [][\A n \in Nodes : Release(n) => holder' = None]_vars

\* @lesson 13-01
NeverLeaderlessForGood == []<>(\E n \in Nodes : belief[n] > 0)

\* @lesson 13-01
ExpiredUnderCrashedLeader == holder \in Nodes /\ left = 0 /\ ~up[holder]

\* @lesson 13-01
LeaderAfterCrashSeen == crashes = MaxCrashes /\ \E n \in Nodes : up[n] /\ belief[n] > 0

\* @lesson 13-04
FullLeaseHeld == \E n \in Nodes : belief[n] = Duration /\ holder = n
=============================================================================
