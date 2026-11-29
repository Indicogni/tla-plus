\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCDrawbridge ------------------------------
(* The course's checks of your BridgeBehindGates. Each runs your drawbridge
   with one hurried operator added, whose bridge moves while the gates are
   open on one side of the step. A BridgeBehindGates that states the rule,
   "the gates are closed before the move and after it", must catch both.
   Leave this file as it is. *)
EXTENDS Drawbridge

\* The bridge comes down and the gates open, in one step.
LowerAndOpen ==
    /\ bridge = "up"
    /\ bridge' = "down"
    /\ gates' = "open"
    /\ UNCHANGED boats

\* The gates close and the bridge lifts, in one step.
CloseAndRaise ==
    /\ bridge = "down"
    /\ gates = "open"
    /\ boats > 0
    /\ bridge' = "up"
    /\ gates' = "closed"
    /\ UNCHANGED boats

LowerSpec == Init /\ [][Next \/ LowerAndOpen]_vars
RaiseSpec == Init /\ [][Next \/ CloseAndRaise]_vars
=============================================================================
