\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE DrawbridgeShortcut ---------------------------
(* Step 4 of the exercise, committed: the solved drawbridge plus a controller
   shortcut that lowers the bridge and opens the gates in one step. *)
EXTENDS Drawbridge

LowerAndOpen ==
    /\ bridge = "up"
    /\ bridge' = "down"
    /\ gates' = "open"
    /\ UNCHANGED boats

ShortcutNext ==
    \/ Next
    \/ LowerAndOpen

ShortcutSpec == Init /\ [][ShortcutNext]_vars
=============================================================================
