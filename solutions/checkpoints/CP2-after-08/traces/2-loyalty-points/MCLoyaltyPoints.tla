\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCLoyaltyPoints ---------------------------
(* A check on the answer to trace task 2, not a lesson model. The answer
   says that in every shortest violating run the ledger reads X, Y, X: the
   repeated stamp is for the purchase handled two messages earlier, never
   the one handled just before. It also says that a service which
   remembers every id it has stamped, not only the last, obeys the rule.
   TLC breaks ties between equally short traces in its own way, so this
   module checks the description against every shortest violating run. *)
EXTENDS LoyaltyPoints, TLC

\* A state that breaks the rule at most six levels from the start (an
\* initial state is at level 1): as short as a violating run gets here.
ShortestBreak == ~OneStampPerPurchase /\ TLCGet("level") <= 6

\* What the answer says about the last state of any such run.
ShortestTraceShape ==
    ShortestBreak =>
        /\ Len(stamps) = 3
        /\ stamps[1] = stamps[3]
        /\ stamps[2] # stamps[1]
        /\ lastId = stamps[3]

\* A bound for the run: see MCLoyaltyPoints.cfg.
LedgerBound == Len(stamps) <= 3

\* The fix: the service remembers every purchase it has stamped. The ledger
\* already holds them; the bug was checking only its last entry.
Stamped == {stamps[i] : i \in 1..Len(stamps)}

FixedAward(u) ==
    /\ [id |-> u] \in net
    /\ u \notin Stamped
    /\ stamps' = Append(stamps, u)
    /\ lastId' = u
    /\ UNCHANGED net

FixedNext ==
    \/ \E u \in Purchases : Report(u)
    \/ \E u \in Purchases : FixedAward(u)

FixedSpec == Init /\ [][FixedNext]_vars

\* Witness for the fixed spec: every purchase has its stamp.
AllStamped == Stamped = Purchases
=============================================================================
