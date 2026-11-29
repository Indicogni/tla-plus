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
TypeOK ==
    /\ bot \in {"ready", "waiting", "done", "escalated"}
    /\ signedOff \in BOOLEAN
    /\ extId \in 0..MaxTries
    /\ tries \in 0..MaxTries
    /\ outbox \subseteq ExtIds
    /\ known \subseteq ExtIds
    /\ tickets \in 0..MaxTries
    /\ restarts \in 0..MaxRestarts
\* <<< GAP g1

\* >>> GAP g2 (gate): the ticket is drafted; nothing is signed off, filed or known.
Init ==
    /\ bot = "ready"
    /\ signedOff = FALSE
    /\ extId = 0
    /\ tries = 0
    /\ outbox = {}
    /\ known = {}
    /\ tickets = 0
    /\ restarts = 0
\* <<< GAP g2

\* >>> GAP g3 (gate): the on-call engineer signs the ticket off.
SignOff ==
    /\ ~signedOff
    /\ signedOff' = TRUE
    /\ UNCHANGED << bot, extId, tries, outbox, known, tickets, restarts >>
\* <<< GAP g3

\* >>> GAP g4 (gate): the bot files the ticket, only once it is signed off and while tries are left.
File ==
    /\ bot = "ready"
    /\ signedOff
    /\ tries < MaxTries
    /\ LET id == IF extId = 0 THEN tries + 1 ELSE extId
       IN  /\ extId' = id
           /\ outbox' = outbox \cup {id}
    /\ tries' = tries + 1
    /\ bot' = "waiting"
    /\ UNCHANGED << signedOff, known, tickets, restarts >>
\* <<< GAP g4

\* >>> GAP g5 (gate): the bot stops waiting; the request may still be on its way.
Timeout ==
    /\ bot = "waiting"
    /\ bot' = "ready"
    /\ UNCHANGED << signedOff, extId, tries, outbox, known, tickets, restarts >>
\* <<< GAP g5

\* >>> GAP g6 (gate): the tracker handles request id; it creates a ticket only for an id it does not know.
Create(id) ==
    /\ id \in outbox
    /\ outbox' = outbox \ {id}
    /\ tickets' = IF id \in known THEN tickets ELSE tickets + 1
    /\ known' = known \cup {id}
    /\ UNCHANGED << bot, signedOff, extId, tries, restarts >>
\* <<< GAP g6

\* >>> GAP g7 (gate): the waiting bot looks its external id up in the tracker and finds it handled.
Lookup ==
    /\ bot = "waiting"
    /\ extId \in known
    /\ bot' = "done"
    /\ UNCHANGED << signedOff, extId, tries, outbox, known, tickets, restarts >>
\* <<< GAP g7

\* >>> GAP g8 (gate): out of tries, the bot escalates to a human.
Escalate ==
    /\ bot = "ready"
    /\ tries = MaxTries
    /\ bot' = "escalated"
    /\ UNCHANGED << signedOff, extId, tries, outbox, known, tickets, restarts >>
\* <<< GAP g8

\* >>> GAP g9 (gate): no sign-off has arrived and nothing was filed; the bot stops waiting and escalates to a human.
StandDown ==
    /\ bot = "ready"
    /\ ~signedOff
    /\ bot' = "escalated"
    /\ UNCHANGED << signedOff, extId, tries, outbox, known, tickets, restarts >>
\* <<< GAP g9

\* >>> GAP g10 (gate): the bot is restarted; only its memory is lost.
Restart ==
    /\ restarts < MaxRestarts
    /\ bot \in {"ready", "waiting"}
    /\ bot' = "ready"
    /\ restarts' = restarts + 1
    /\ extId' = 0
    /\ UNCHANGED << signedOff, tries, outbox, known, tickets >>
\* <<< GAP g10

\* >>> GAP g11 (gate): a finished or escalated bot does nothing more.
Halt ==
    /\ bot \in {"done", "escalated"}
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
\* Fairness on the bot's own steps only: its process keeps running, so a
\* step it can take does not stay possible for ever untaken. Nothing is
\* assumed of the on-call engineer, which is why StandDown exists: a sign-off
\* that never comes ends the run instead of hanging it. The tracker needs no
\* fairness, because the timer and the try limit end every wait.
Spec ==
    /\ Init
    /\ [][Next]_vars
    /\ WF_vars(File)
    /\ WF_vars(Timeout)
    /\ WF_vars(Lookup)
    /\ WF_vars(Escalate)
    /\ WF_vars(StandDown)
\* <<< GAP g12

\* >>> GAP g13 (gate): your witnesses.
FiledAfterRestart == bot = "done" /\ tickets = 1 /\ restarts = MaxRestarts
FiledOnRetry == bot = "done" /\ tickets = 1 /\ tries = MaxTries
\* <<< GAP g13
=============================================================================
