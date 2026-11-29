\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE MCPriceCacheBound --------------------------
(* Evidence for the review answer, not a lesson model. The agent's
   simulation sampled behaviors of at most five steps. This wrapper asks the
   same question of every reachable state instead of a sample: does any
   state within MaxSteps steps of the start break Fresh? TLC searches breadth
   first, so TLCGet("level") is the length of the shortest run to a state,
   counted in states: an initial state is at level 1. *)
EXTENDS AgentPriceCache, TLC

CONSTANT MaxSteps   \* the cfgs use 5 (the agent's depth) and 6

\* Fresh, in every state that some run of at most MaxSteps steps reaches.
FreshWithin == TLCGet("level") <= MaxSteps + 1 => Fresh
=============================================================================
