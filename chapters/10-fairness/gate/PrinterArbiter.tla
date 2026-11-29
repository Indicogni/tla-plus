\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE PrinterArbiter ----------------------------
(* One office printer shared by N desks. Each desk queues at most one job at
   a time. An arbiter walks round the desks in a fixed order: when the
   printer is free it prints the job of the desk whose turn it is, or moves
   the turn on if that desk has nothing queued. Between jobs the printer may
   go offline to install an update, and it comes back by itself. It abstracts
   away page counts, paper, jams and how long a job or an update takes. *)
EXTENDS Naturals

CONSTANT N  \* desks, numbered 1..N; the grader uses 3, enough for one desk
            \* to sit between two others that keep printing

Clients == 1..N

\* The desk after c, wrapping round from N to 1.
Succ(c) == IF c = N THEN 1 ELSE c + 1

VARIABLES
    waiting,    \* the set of desks with a job queued
    turn,       \* the desk the arbiter is looking at
    printing,   \* the desk whose job is printing, or 0 while the printer is free
    online      \* FALSE while the printer is offline, installing an update

vars == << waiting, turn, printing, online >>

\* >>> GAP g1 (gate): the type of each variable.
TypeOK == TRUE                               \* GAP
\* <<< GAP g1

\* >>> GAP g2 (gate): no job queued, the arbiter looking at desk 1, the printer free and online.
Init == FALSE                                \* GAP
\* <<< GAP g2

\* >>> GAP g3 (gate): desk c queues a job, if it has none queued and none printing.
Submit(c) == FALSE                           \* GAP
\* <<< GAP g3

\* >>> GAP g4 (gate): the printer is free and online, and the desk whose turn it is has a job queued: print it.
Grant == FALSE                               \* GAP
\* <<< GAP g4

\* >>> GAP g5 (gate): the printer is free and the desk whose turn it is has nothing queued: move the turn on, online or not.
Skip == FALSE                                \* GAP
\* <<< GAP g5

\* >>> GAP g6 (gate): the job finishes; the printer is free again and the turn moves on.
Finish == FALSE                              \* GAP
\* <<< GAP g6

\* >>> GAP g7 (gate): between jobs, the online printer goes offline to install an update.
GoOffline == FALSE                           \* GAP
\* <<< GAP g7

\* >>> GAP g8 (gate): the offline printer finishes its update and comes back online.
GoOnline == FALSE                            \* GAP
\* <<< GAP g8

Next ==
    \/ \E c \in Clients : Submit(c)
    \/ Grant
    \/ Skip
    \/ Finish
    \/ GoOffline
    \/ GoOnline

\* >>> GAP g9 (gate): the behavior spec, with the fairness that makes every queued job print, and only fairness you can name a mechanism for.
Spec == Init /\ [][Next]_vars                \* GAP
\* <<< GAP g9

\* Witness your cfg must reach: one job prints while every other desk waits.
FullHouse == printing # 0 /\ waiting = Clients \ {printing}
=============================================================================
