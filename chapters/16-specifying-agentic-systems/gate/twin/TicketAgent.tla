\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE TicketAgent -----------------------------
(* A triage bot files one ticket for an incident, once the on-call engineer
   has signed it off. The tracker ignores a ticket whose external id it
   already knows. The bot can time out and retry, and can be restarted; its
   log survives a restart and its memory does not. It abstracts away the
   ticket's text, the tracker's fields, and how long anything takes. *)
EXTENDS Naturals

CONSTANTS
    MaxTries,       \* filing attempts allowed; the grader uses 2, one retry
    MaxRestarts     \* restarts allowed; the grader uses 1

ExtIds == 1..MaxTries

VARIABLES
    bot,        \* "ready", "waiting", "done" or "escalated"; in memory
    signedOff,  \* TRUE once the on-call engineer signed the ticket off; in the log
    extId,      \* the ticket's external id, 0 until the first attempt; in the log
    tries,      \* filing attempts so far; in the log
    outbox,     \* ids of create requests on their way to the tracker
    known,      \* ids the tracker has handled: its dedupe table
    tickets,    \* tickets the tracker created
    restarts    \* restarts so far

vars == << bot, signedOff, extId, tries, outbox, known, tickets, restarts >>

\* >>> GAP g1 (gate): the type of every variable.
TypeOK == TRUE                              \* GAP
\* <<< GAP g1

\* >>> GAP g2 (gate): the ticket is drafted; nothing is signed off, filed or known.
Init == FALSE                               \* GAP
\* <<< GAP g2

\* >>> GAP g3 (gate): the on-call engineer signs the ticket off.
SignOff ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g3

\* >>> GAP g4 (gate): the bot files the ticket, only once it is signed off and while tries are left.
File ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g4

\* >>> GAP g5 (gate): the bot stops waiting; the request may still be on its way.
Timeout ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g5

\* >>> GAP g6 (gate): the tracker handles request id; it creates a ticket only for an id it does not know.
Create(id) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g6

\* >>> GAP g7 (gate): the waiting bot looks its external id up in the tracker and finds it handled.
Lookup ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g7

\* >>> GAP g8 (gate): out of tries, the bot escalates to a human.
Escalate ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g8

\* >>> GAP g9 (gate): no sign-off has arrived and nothing was filed; the bot stops waiting and escalates to a human.
StandDown ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g9

\* >>> GAP g10 (gate): the bot is restarted; only its memory is lost.
Restart ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g10

\* >>> GAP g11 (gate): a finished or escalated bot does nothing more.
Halt ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g11

Next ==
    \/ SignOff
    \/ File
    \/ Timeout
    \/ \E id \in ExtIds : Create(id)
    \/ Lookup
    \/ Escalate
    \/ StandDown
    \/ Restart
    \/ Halt

\* >>> GAP g12 (gate): the behavior spec, with the fairness your Liveness needs.
Spec == Init /\ [][Next]_vars              \* GAP
\* <<< GAP g12

\* >>> GAP g13 (gate): your witnesses.
FiledAfterRestart == FALSE                 \* GAP
FiledOnRetry == FALSE                      \* GAP
\* <<< GAP g13
=============================================================================
