\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for gate 14 (bins), run on the south log (see Hidden.cfg).
   The engine copies this file to GateHidden.tla. Every name starts with
   Hidden, so that no helper of the learner's can clash with it.

   The engine runs one hidden replay, and a replay tests only the clause
   that rejects its first divergence (here Pick's left, at line 5). The other
   clauses are tested two ways, both evaluated during that replay:

   - HiddenSafetySeesEachBin evaluates the learner's Safety at a state with
     one bin below empty, through an instance that substitutes stock.
   - The HiddenProbe properties evaluate one matcher on a step of our
     choosing. HiddenProbe(pre, post, k) maps the replay's first step
     (l = 0 to l = 1) to the step from pre to post on log line k + 1, so
     [][l = 0 => ~HiddenProbe(pre, post, k)!Pick]_vars fails exactly when the
     learner's Pick allows that step. Each probe uses a line whose logged
     value is consistent with the step, so that only the clause it targets
     can refuse it. The reference refuses every probe. *)
EXTENDS BinTraceProps

\* @lesson 14-04
HiddenStopsAtDivergence == l < 5

\* @lesson 14-02
HiddenReachesDivergence == l = 4

\* @lesson 14-03
HiddenDivergenceAnswer == l \in Nat => Divergence = <<"south", 5>>

\* @lesson 14-02
HiddenNeverBelowEmpty == \A b \in Bins : stock[b] >= 0

HiddenSafetyAt(s) == INSTANCE BinTraceProps WITH stock <- s, l <- 0

\* @lesson 14-05
HiddenSafetySeesEachBin ==
    l \in Nat => \A b \in Bins : ~HiddenSafetyAt([x \in Bins |-> IF x = b THEN -1 ELSE 0])!Safety

HiddenStock(a, b) == [x \in Bins |-> IF x = "A" THEN a ELSE b]

HiddenProbe(pre, post, k) ==
    INSTANCE BinTrace WITH stock <- IF l = 0 THEN pre ELSE post,
                           l <- IF l = 0 THEN k ELSE k + 1

\* Line 9, pick A 2 left -1: A holds 1, so the pick takes more than there is.
\* @lesson 14-02
HiddenPickNeedsStock ==
    [][l = 0 => ~HiddenProbe(HiddenStock(1, 0), HiddenStock(-1, 0), 8)!Pick]_vars

\* Line 10, move B to A 4 left -1: B holds 3, so the move takes more than there is.
\* @lesson 14-02
HiddenMoveNeedsStock ==
    [][l = 0 => ~HiddenProbe(HiddenStock(0, 3), HiddenStock(4, -1), 9)!Move]_vars

\* Line 4, move B to A 1 left 3, from B holding 5: B is left with 4, not 3.
\* The first probe computes the new stock and ignores left; the second takes
\* the logged left as the new stock of the source bin.
\* @lesson 14-04
HiddenMoveChecksLeft ==
    [][l = 0 => /\ ~HiddenProbe(HiddenStock(0, 5), HiddenStock(1, 4), 3)!Move
                /\ ~HiddenProbe(HiddenStock(0, 5), HiddenStock(1, 3), 3)!Move]_vars
=============================================================================
