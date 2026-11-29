\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE EmailAgent -----------------------------
(* An agent sends one email for its user, once a human has approved it. The
   mail service drops a message whose id it has already seen. The agent can
   time out and retry, and can crash and restart; its log survives a crash
   and its memory does not. It abstracts away the email's content, the
   recipient, and how long anything takes. *)
EXTENDS Naturals

CONSTANTS
    MaxAttempts,    \* sends allowed; the grader uses 2, one retry
    MaxCrashes      \* crashes allowed; the grader uses 1

Ids == 1..MaxAttempts

VARIABLES
    agent,      \* "ready", "waiting", "done" or "gaveup"; in memory
    approved,   \* TRUE once a human approved the email; in the log
    msgId,      \* the email's message id, 0 until the first send; in the log
    attempts,   \* sends so far; in the log
    wire,       \* ids of messages on their way to the mail service
    seen,       \* ids the mail service has handled: its dedupe table
    delivered,  \* emails that reached the recipient's inbox
    crashes     \* crashes so far

vars == << agent, approved, msgId, attempts, wire, seen, delivered, crashes >>

\* >>> GAP g1 (gate): the type of every variable.
TypeOK == TRUE                              \* GAP
\* <<< GAP g1

\* >>> GAP g2 (gate): the draft is ready, nothing is approved, sent or seen.
Init == FALSE                               \* GAP
\* <<< GAP g2

\* >>> GAP g3 (gate): a human approves the email.
Approve ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g3

\* >>> GAP g4 (gate): the agent sends the email, only once it is approved and while attempts are left.
Send ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g4

\* >>> GAP g5 (gate): the agent stops waiting; the message may still be on its way.
Timeout ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g5

\* >>> GAP g6 (gate): the mail service handles message id; it delivers only an id it has not seen.
Deliver(id) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g6

\* >>> GAP g7 (gate): the waiting agent asks the service about its message id and learns it was handled.
Confirm ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g7

\* >>> GAP g8 (gate): out of attempts, the agent tells its user it failed.
GiveUp ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g8

\* >>> GAP g9 (gate): no approval has arrived and nothing was sent; the agent stops waiting and tells its user.
Abandon ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g9

\* >>> GAP g10 (gate): the agent crashes and restarts; only its memory is lost.
Crash ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g10

\* >>> GAP g11 (gate): a finished or abandoned agent does nothing more.
Halt ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g11

Next ==
    \/ Approve
    \/ Send
    \/ Timeout
    \/ \E id \in Ids : Deliver(id)
    \/ Confirm
    \/ GiveUp
    \/ Abandon
    \/ Crash
    \/ Halt

\* >>> GAP g12 (gate): the behavior spec, with the fairness your Liveness needs.
Spec == Init /\ [][Next]_vars              \* GAP
\* <<< GAP g12

\* >>> GAP g13 (gate): your witnesses.
SentAfterCrash == FALSE                    \* GAP
SentOnRetry == FALSE                       \* GAP
\* <<< GAP g13
=============================================================================
