\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCTurnstile ------------------------------
(* Your witness W, checked the way ./tla checks every witness: NotW is an
   invariant, and a violation of it is the evidence that W is reachable.
   JammedSpec is a mutant whose arm never turns: Push is gone from Next.
   Every safety property of the real turnstile holds on it. Leave this file
   and MCTurnstile.jammed.cfg as they are. *)
EXTENDS Turnstile

NotW == ~W

JammedNext ==
    \/ Coin
    \/ Done

JammedSpec == Init /\ [][JammedNext]_vars
=============================================================================
