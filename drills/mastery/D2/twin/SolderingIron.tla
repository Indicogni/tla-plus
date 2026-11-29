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
                \* back round to. The grader uses 4, so that a wrap written
                \* for three benches fails.

VARIABLES
    fixer,      \* fixer[b]: "tinkering", "waiting" or "soldering"
    iron,       \* the bench the iron is on, or the bench it is being carried to
    moving      \* TRUE while the iron is being carried to bench iron, on nobody's bench

vars == << fixer, iron, moving >>

Benches == 0..(N - 1)

\* >>> GAP g1 (drill): helper definitions, if you want any.
\* Write any helpers here, then delete this line.  \* GAP
\* <<< GAP g1

\* >>> GAP g2 (drill): the type of every variable.
TypeOK == TRUE                               \* GAP
\* <<< GAP g2

\* >>> GAP g3 (drill): nobody is waiting, and the iron is on bench 0.
Init == FALSE                                \* GAP
\* <<< GAP g3

\* >>> GAP g4 (drill): the volunteer at bench b finds a joint that needs soldering.
Need(b) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g4

\* >>> GAP g5 (drill): the volunteer at bench b finds another way and stops waiting.
Manage(b) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g5

\* >>> GAP g6 (drill): the volunteer at bench b starts soldering.
Solder(b) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g6

\* >>> GAP g7 (drill): the volunteer at bench b finishes the joint.
Finish(b) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g7

\* >>> GAP g8 (drill): the volunteer at bench b, with nothing to solder, passes the iron on.
PassOn(b) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g8

\* >>> GAP g9 (drill): the iron arrives on bench b.
Receive(b) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g9

Next ==
    \/ \E b \in Benches : Need(b)
    \/ \E b \in Benches : Manage(b)
    \/ \E b \in Benches : Solder(b)
    \/ \E b \in Benches : Finish(b)
    \/ \E b \in Benches : PassOn(b)
    \/ \E b \in Benches : Receive(b)

\* >>> GAP g10 (drill): the behavior spec, with the least fairness that keeps the promise.
Spec == Init /\ [][Next]_vars                \* GAP
\* <<< GAP g10

\* >>> GAP g11 (drill): your witnesses, named in the cfg header.
LastBenchSoldering == FALSE                  \* GAP
IronGoesRound == FALSE                       \* GAP
\* <<< GAP g11
=============================================================================
