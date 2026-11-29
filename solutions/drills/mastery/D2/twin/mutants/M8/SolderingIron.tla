\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE SolderingIron ----------------------------
(* A repair cafe with one good soldering iron. The benches stand round the
   hall and the iron, in its heavy stand, goes round them one bench at a
   time, always in the same direction. It abstracts away the broken kettles,
   how long a joint takes and the iron's temperature: a volunteer needs the
   iron, the iron comes round, the volunteer solders. *)
EXTENDS Naturals

CONSTANT
    N           \* benches round the hall, numbered 0 to N - 1. Your cfg uses 3:
                \* the iron can pass a bench that does not need it on its way
                \* to a waiting one and still have a bench behind it to come
                \* back round to. The grader uses 4, so that the wrap is not
                \* a special case.

VARIABLES
    fixer,      \* fixer[b]: "tinkering", "waiting" or "soldering"
    iron,       \* the bench the iron is on, or the bench it is being carried to
    moving      \* TRUE while the iron is being carried to bench iron, on nobody's bench

vars == << fixer, iron, moving >>

Benches == 0..(N - 1)

\* >>> GAP g1 (drill): helper definitions, if you want any.
\* The next bench round the hall from bench b: the iron always goes this way.
NextBench(b) == (b + 1) % N
\* <<< GAP g1

\* >>> GAP g2 (drill): the type of every variable.
TypeOK ==
    /\ fixer \in [Benches -> {"tinkering", "waiting", "soldering"}]
    /\ iron \in Benches
    /\ moving \in BOOLEAN
\* <<< GAP g2

\* >>> GAP g3 (drill): nobody is waiting, and the iron is on bench 0.
Init ==
    /\ fixer = [b \in Benches |-> "tinkering"]
    /\ iron = 0
    /\ moving = FALSE
\* <<< GAP g3

\* >>> GAP g4 (drill): the volunteer at bench b finds a joint that needs soldering.
Need(b) ==
    /\ fixer[b] = "tinkering"
    /\ fixer' = [fixer EXCEPT ![b] = "waiting"]
    /\ UNCHANGED << iron, moving >>
\* <<< GAP g4

\* >>> GAP g5 (drill): the volunteer at bench b finds another way and stops waiting.
\* Only while the iron is not on b's bench: with the iron there, a waiting volunteer solders.
Manage(b) ==
    /\ fixer[b] = "waiting"
    /\ ~(iron = b /\ ~moving)
    /\ fixer' = [fixer EXCEPT ![b] = "tinkering"]
    /\ UNCHANGED << iron, moving >>
\* <<< GAP g5

\* >>> GAP g6 (drill): the volunteer at bench b starts soldering.
Solder(b) ==
    /\ fixer[b] = "waiting"
    /\ iron = b
    /\ ~moving
    /\ fixer' = [fixer EXCEPT ![b] = "soldering"]
    /\ UNCHANGED << iron, moving >>
\* <<< GAP g6

\* >>> GAP g7 (drill): the volunteer at bench b finishes the joint.
\* Finishing and passing on are one step, so nobody keeps the iron.
Finish(b) ==
    /\ fixer[b] = "soldering"
    /\ fixer' = [fixer EXCEPT ![b] = "tinkering"]
    /\ iron' = NextBench(b)
    /\ moving' = TRUE
\* <<< GAP g7

\* >>> GAP g8 (drill): the volunteer at bench b, with nothing to solder, passes the iron on.
PassOn(b) ==
    /\ iron = b
    /\ ~moving
    /\ (fixer[b] = "tinkering" \/ (b = N - 1 /\ fixer[b] = "waiting"))
    /\ iron' = NextBench(b)
    /\ moving' = TRUE
    /\ UNCHANGED fixer
\* <<< GAP g8

\* >>> GAP g9 (drill): the iron arrives on bench b.
Receive(b) ==
    /\ iron = b
    /\ moving
    /\ moving' = FALSE
    /\ UNCHANGED << fixer, iron >>
\* <<< GAP g9

Next ==
    \/ \E b \in Benches : Need(b)
    \/ \E b \in Benches : Manage(b)
    \/ \E b \in Benches : Solder(b)
    \/ \E b \in Benches : Finish(b)
    \/ \E b \in Benches : PassOn(b)
    \/ \E b \in Benches : Receive(b)

\* >>> GAP g10 (drill): the behavior spec, with the least fairness that keeps the promise.
\* Nobody owes the café a broken joint or a change of plan, so Need and
\* Manage get no fairness. The rest is routine: a volunteer with nothing to
\* solder passes the iron on, the next one takes it off the stand, a waiting
\* volunteer with the iron solders, and a joint gets finished (the café's
\* ten-minute rule). WF_vars(Next) would not do: a volunteer far from the
\* iron can need it and manage without it for ever, and those steps alone
\* keep Next busy while the iron sits still.
Spec ==
    /\ Init
    /\ [][Next]_vars
    /\ \A b \in Benches : WF_vars(PassOn(b))
    /\ \A b \in Benches : WF_vars(Receive(b))
    /\ \A b \in Benches : WF_vars(Solder(b))
    /\ \A b \in Benches : WF_vars(Finish(b))
\* <<< GAP g10

\* >>> GAP g11 (drill): your witnesses, named in the cfg header.
LastBenchSoldering == fixer[N - 1] = "soldering"
IronGoesRound == moving /\ iron = 0
\* <<< GAP g11
=============================================================================
