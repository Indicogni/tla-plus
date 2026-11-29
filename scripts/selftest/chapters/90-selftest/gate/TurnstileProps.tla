\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE TurnstileProps ----------------------------
(* Your properties for the Turnstile gate. *)
EXTENDS Turnstile

\* >>> GAP g1 (gate): passed never runs ahead of paid.
Safety == TRUE                                \* GAP
\* <<< GAP g1
=============================================================================
