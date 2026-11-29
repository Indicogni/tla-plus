\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE DeliCounter -----------------------------
(* A ticket queue at a long deli counter with stations 1 to Stations. A
   customer at a station takes a ticket and waits at that station's serving
   window. One clerk walks along behind the counter: they keep going one way
   while anyone further that way holds a ticket, then turn round. It
   abstracts away the food, the scales and time: one step moves the clerk
   one station or works one window. *)
EXTENDS Naturals

CONSTANT Stations  \* the grader uses 3: the shortest counter where the clerk
                   \* can pass a station on the way to another one

Places == 1..Stations

VARIABLES
    clerk,   \* the station the clerk is at
    heading, \* "right" or "left": the way the clerk is walking
    tickets, \* the stations where a customer holds a ticket and has not been served
    window   \* window[s] is "open" or "shut"

vars == << clerk, heading, tickets, window >>

\* >>> GAP g1 (gate): what kind of value each variable holds.
TypeOK ==
    /\ clerk \in Places
    /\ heading \in {"right", "left"}
    /\ tickets \subseteq Places
    /\ window \in [Places -> {"open", "shut"}]
\* <<< GAP g1

\* >>> GAP g2 (gate): the start, as the requirement describes it.
Init ==
    /\ clerk = 1
    /\ heading = "right"
    /\ tickets = {}
    /\ window = [s \in Places |-> "shut"]
\* <<< GAP g2

\* >>> GAP g3 (gate): a customer takes a ticket at station s.
TakeTicket(s) ==
    /\ s \notin tickets
    /\ s # clerk
    /\ tickets' = tickets \cup {s}
    /\ UNCHANGED << clerk, heading, window >>
\* <<< GAP g3

\* >>> GAP g4 (gate): the window opens at the clerk's station, which serves the ticket there.
OpenWindow ==
    /\ window[clerk] = "shut"
    /\ clerk \in tickets
    /\ window' = [window EXCEPT ![clerk] = "open"]
    /\ tickets' = tickets \ {clerk}
    /\ UNCHANGED << clerk, heading >>
\* <<< GAP g4

\* >>> GAP g5 (gate): the open window shuts.
ShutWindow ==
    /\ window[clerk] = "open"
    /\ window' = [window EXCEPT ![clerk] = "shut"]
    /\ UNCHANGED << clerk, heading, tickets >>
\* <<< GAP g5

\* >>> GAP g6 (gate): one station to the right, as the requirement allows.
StepRight ==
    /\ heading = "right"
    /\ window[clerk] = "shut"
    /\ clerk \notin tickets
    /\ \E s \in tickets : s > clerk
    /\ clerk' = clerk + 1
    /\ UNCHANGED << heading, tickets, window >>
\* <<< GAP g6

\* >>> GAP g7 (gate): one station to the left, as the requirement allows.
StepLeft ==
    /\ heading = "left"
    /\ window[clerk] = "shut"
    /\ clerk \notin tickets
    /\ \E s \in tickets : s < clerk
    /\ clerk' = clerk - 1
    /\ UNCHANGED << heading, tickets, window >>
\* <<< GAP g7

\* >>> GAP g8 (gate): the clerk turns round.
TurnAround ==
    /\ tickets # {}
    /\ clerk \notin tickets
    /\ IF heading = "right" THEN \A s \in tickets : s < clerk
                            ELSE \A s \in tickets : s > clerk
    /\ heading' = IF heading = "right" THEN "left" ELSE "right"
    /\ UNCHANGED << clerk, tickets, window >>
\* <<< GAP g8

Next ==
    \/ \E s \in Places : TakeTicket(s)
    \/ OpenWindow
    \/ ShutWindow
    \/ StepRight
    \/ StepLeft
    \/ TurnAround

\* >>> GAP g9 (gate): the behaviors, plus the assumption your Liveness needs. Say in a comment what it assumes.
\* The assumption: the counter does not stop while a real step is possible.
\* TakeTicket is in Next, so it also says that, when no station is waiting,
\* a customer takes a ticket: customers keep coming.
Spec == Init /\ [][Next]_vars /\ WF_vars(Next)
\* <<< GAP g9

\* The witness your cfg must reach: the window opens at the last station.
ServedLastStation == window[Stations] = "open"
=============================================================================
