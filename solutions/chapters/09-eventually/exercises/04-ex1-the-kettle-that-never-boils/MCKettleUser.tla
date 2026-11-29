\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCKettleUser ----------------------------
(* Course-written evidence for EXPLAIN.md: what the WF_vars(Next) in the
   solution's Spec says about the person at the switch. Next includes
   SwitchOn, so the assumption also makes someone switch the kettle on
   again whenever that is the only real step. *)
EXTENDS Kettle

\* The kettle is switched on again and again, for ever.
SwitchedOnAgainAndAgain == []<>(power = "on")
=============================================================================
