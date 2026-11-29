\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE FerryProps ----------------------------
(* Your properties for the Ferry gate. *)
EXTENDS Ferry

\* >>> GAP g1 (gate): boarded never runs ahead of tickets.
Safety == TRUE                                \* GAP
\* <<< GAP g1
=============================================================================
