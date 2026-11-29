\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE CachedRegisterProps -------------------------
(* Your property and your refinement mapping for the cache gate. The grader
   checks Safety on your spec, on the reference spec and on every mutant, and
   checks Ref!Spec on your spec. *)
EXTENDS CachedRegister

\* >>> GAP g1 (gate): the cache never serves a stale value, and never drops a store memory has not seen. State it over valid, dirty, line and mem.
Safety ==
    /\ (valid /\ ~dirty) => line = mem
    /\ dirty => valid
\* <<< GAP g1

\* >>> GAP g2 (gate): the mapping. Which value does the register hold, read off the cache's variables? (req keeps its name and needs no substitution.)
Ref == INSTANCE GateRef WITH reg <- IF dirty THEN line ELSE mem
\* <<< GAP g2
=============================================================================
