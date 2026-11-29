\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE SolderingIronProps --------------------------
(* Your properties and your refinement mapping for drill D2-twin. The grader
   checks Safety and Liveness on the reference spec and on every mutant, and
   Ref!Spec and Ref!Liveness on your spec. SolderingIronProps.live.cfg checks
   all of them on your spec, for your own runs. *)
EXTENDS SolderingIron

\* >>> GAP g1 (drill): one joint at a time, and only with the iron on the bench.
Safety == \A b \in Benches : fixer[b] = "soldering" => (iron = b /\ ~moving)
\* <<< GAP g1

\* >>> GAP g2 (drill): no volunteer waits for ever: a waiting volunteer manages without or gets the iron.
Liveness == \A b \in Benches : (fixer[b] = "waiting") ~> (fixer[b] # "waiting")
\* <<< GAP g2

\* >>> GAP g3 (drill): the mapping. Who is on the host's clipboard, read off the cafe's variables?
Ref == INSTANCE GateRef WITH asking <- {b \in Benches : fixer[b] = "waiting"},
                             lent <- {b \in Benches : fixer[b] = "soldering"}
\* <<< GAP g3

\* For your own runs of SolderingIronProps.live.cfg: the cfg names these three.
FollowsClipboard == Ref!Spec
ClipboardLiveness == Ref!Liveness
ClipboardIronLent == Ref!IronLent
=============================================================================
