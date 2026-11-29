\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE LaptopLockersProps -------------------------
(* Your two properties for the laptop lockers. The grader checks Safety on
   your spec, on the reference spec, and on every mutant.
   LaptopLockersProps.cfg checks both on your spec. The nine MCShortcuts cfgs
   check both on your Next plus one extra move: OneAtATime must reject eight
   moves that each shift two laptops, and accept one that shifts a single
   laptop (loan). *)
EXTENDS LaptopLockers

\* >>> GAP g1 (checkpoint): no laptop is ever lost or counted twice, and the light never lies. State it in terms of the variables and the constants.
Safety ==
    /\ stored + lent + atDesk = Laptops
    /\ (light = "green" <=> stored > 0)
\* <<< GAP g1

\* >>> GAP g2 (checkpoint): laptops move one at a time. This one is a rule about steps, not states.
\* No count goes up or down by more than one in a step. Together with the
\* first line of Safety, which keeps the total at Laptops, the counts then
\* change as if one laptop moved from one place to another, or none. The
\* model keeps only counts, so it cannot tell such a step from two moves with
\* the same net effect, such as a borrow and a fix in one step.
\* [][Next]_vars is not an answer: it holds of every behavior of Spec by
\* definition, so it checks nothing, and it rejects DeskLoan, which moves
\* one laptop (MCShortcuts.loan).
OneAtATime ==
    [][ /\ stored' <= stored + 1 /\ stored <= stored' + 1
        /\ lent' <= lent + 1 /\ lent <= lent' + 1
        /\ atDesk' <= atDesk + 1 /\ atDesk <= atDesk' + 1
      ]_<<stored, lent, atDesk>>
\* <<< GAP g2
=============================================================================
