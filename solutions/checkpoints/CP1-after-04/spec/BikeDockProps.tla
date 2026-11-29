\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE BikeDockProps ----------------------------
(* Your two properties for the bike dock. The grader checks Safety on your
   spec, on the reference spec, and on every mutant. BikeDockProps.cfg checks
   both on your spec. The nine MCShortcuts cfgs check both on your Next plus
   one extra move: OneAtATime must reject eight moves that each shift two
   bikes, and accept one that shifts a single bike (handout). *)
EXTENDS BikeDock

\* >>> GAP g1 (checkpoint): no bike is ever lost or counted twice, and the sign never lies. State it in terms of the variables and the constants.
Safety ==
    /\ docked + riding + shed = Fleet
    /\ (sign = "bikes" <=> docked > 0)
\* <<< GAP g1

\* >>> GAP g2 (checkpoint): bikes move one at a time. This one is a rule about steps, not states.
\* No count goes up or down by more than one in a step. Together with the
\* first line of Safety, which keeps the total at Fleet, the counts then
\* change as if one bike moved from one place to another, or none. The model
\* keeps only counts, so it cannot tell such a step from two moves with the
\* same net effect, such as a rent and a repair in one step.
\* [][Next]_vars is not an answer: it holds of every behavior of Spec by
\* definition, so it checks nothing, and it rejects ShedHandout, which moves
\* one bike (MCShortcuts.handout).
OneAtATime ==
    [][ /\ docked' <= docked + 1 /\ docked <= docked' + 1
        /\ riding' <= riding + 1 /\ riding <= riding' + 1
        /\ shed' <= shed + 1 /\ shed <= shed' + 1
      ]_<<docked, riding, shed>>
\* <<< GAP g2
=============================================================================
