\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for drill D2-twin (the repair cafe and its one soldering
   iron). The engine copies this file to GateHidden.tla and checks it against
   the learner's spec and mapping. Names start with Hidden so that they
   cannot clash with the learner's helpers. *)
EXTENDS SolderingIronProps, FiniteSets

HiddenHasIron(b) == iron = b /\ ~moving

\* @lesson 03-05
HiddenTypes ==
    /\ fixer \in [Benches -> {"tinkering", "waiting", "soldering"}]
    /\ iron \in Benches
    /\ moving \in BOOLEAN

\* @lesson 06-04
HiddenOneJointAtATime == Cardinality({b \in Benches : fixer[b] = "soldering"}) <= 1

\* @lesson 06-03
HiddenSolderOnlyWithTheIron == \A b \in Benches : fixer[b] = "soldering" => HiddenHasIron(b)

\* Nothing the requirement allows is forbidden: a spec that stops a volunteer
\* needing the iron or managing without it, or holds the iron up, passes
\* every check above.
\* @lesson 02-04
HiddenVolunteersAreFree ==
    \A b \in Benches :
        /\ fixer[b] = "tinkering" => ENABLED Need(b)
        /\ (fixer[b] = "waiting" /\ ~HiddenHasIron(b)) => ENABLED Manage(b)

\* @lesson 02-04
HiddenIronIsNeverHeldUp ==
    \A b \in Benches :
        /\ (fixer[b] = "waiting" /\ HiddenHasIron(b)) => ENABLED Solder(b)
        /\ fixer[b] = "soldering" => ENABLED Finish(b)
        /\ (fixer[b] = "tinkering" /\ HiddenHasIron(b)) => ENABLED PassOn(b)
        /\ (iron = b /\ moving) => ENABLED Receive(b)

\* @lesson 04-03
HiddenIronGoesToTheNextBench == [][(~moving /\ moving') => iron' = (iron + 1) % N]_vars

\* @lesson 02-02
HiddenIronMovesOnlyWhenPassed == [][iron' # iron => (~moving /\ moving')]_vars

\* @lesson 02-01
HiddenWaitingVolunteerSoldersFirst == [][(~moving /\ moving') => fixer[iron] # "waiting"]_vars

\* @lesson 02-01
HiddenNoManagingWithTheIron ==
    [][\A b \in Benches : (fixer[b] = "waiting" /\ fixer'[b] = "tinkering") => ~HiddenHasIron(b)]_vars

\* @lesson 02-01
HiddenSolderingNeedsAWait ==
    [][\A b \in Benches : (fixer[b] # "soldering" /\ fixer'[b] = "soldering") => fixer[b] = "waiting"]_vars

\* @lesson 02-02
HiddenFinishPassesOn ==
    [][\A b \in Benches : (fixer[b] = "soldering" /\ fixer'[b] # "soldering") =>
            /\ fixer'[b] = "tinkering"
            /\ moving'
            /\ iron' = (b + 1) % N]_vars

\* @lesson 10-02
HiddenNobodyWaitsForever == \A b \in Benches : (fixer[b] = "waiting") ~> (fixer[b] # "waiting")

\* @lesson 10-05
HiddenIronKeepsMoving == []<>moving

\* The mapping must see who has the iron. Without this, a mapping that lends
\* the iron to nobody passes Ref!Spec: every joint looks like a withdrawal.
\* @lesson 11-03
HiddenMappingSeesTheLoan ==
    [][\A b \in Benches :
         /\ (fixer[b] = "waiting" /\ fixer'[b] = "soldering") => Ref!Lend(b)
         /\ (fixer[b] = "soldering" /\ fixer'[b] = "tinkering") => Ref!Return(b)]_vars

\* Witnesses.
\* @lesson 06-02
HiddenEveryoneElseWaiting ==
    \E b \in Benches :
        /\ fixer[b] = "soldering"
        /\ \A o \in Benches \ {b} : fixer[o] = "waiting"

\* @lesson 10-03
HiddenIronOnItsWayToAWaitingBench == moving /\ fixer[iron] = "waiting"

\* @lesson 10-05
HiddenNothingToSolderWhileOthersWait ==
    /\ ~moving
    /\ fixer[iron] = "tinkering"
    /\ \E b \in Benches : fixer[b] = "waiting"
=============================================================================
