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
TypeOK ==
    /\ agent \in {"ready", "waiting", "done", "gaveup"}
    /\ approved \in BOOLEAN
    /\ msgId \in 0..MaxAttempts
    /\ attempts \in 0..MaxAttempts
    /\ wire \subseteq Ids
    /\ seen \subseteq Ids
    /\ delivered \in 0..MaxAttempts
    /\ crashes \in 0..MaxCrashes
\* <<< GAP g1

\* >>> GAP g2 (gate): the draft is ready, nothing is approved, sent or seen.
Init ==
    /\ agent = "ready"
    /\ approved = FALSE
    /\ msgId = 0
    /\ attempts = 0
    /\ wire = {}
    /\ seen = {}
    /\ delivered = 0
    /\ crashes = 0
\* <<< GAP g2

\* >>> GAP g3 (gate): a human approves the email.
Approve ==
    /\ ~approved
    /\ approved' = TRUE
    /\ UNCHANGED << agent, msgId, attempts, wire, seen, delivered, crashes >>
\* <<< GAP g3

\* >>> GAP g4 (gate): the agent sends the email, only once it is approved and while attempts are left.
Send ==
    /\ agent = "ready"
    /\ approved
    /\ attempts < MaxAttempts
    /\ LET id == IF msgId = 0 THEN attempts + 1 ELSE msgId
       IN  /\ msgId' = id
           /\ wire' = wire \cup {id}
    /\ attempts' = attempts + 1
    /\ agent' = "waiting"
    /\ UNCHANGED << approved, seen, delivered, crashes >>
\* <<< GAP g4

\* >>> GAP g5 (gate): the agent stops waiting; the message may still be on its way.
Timeout ==
    /\ agent = "waiting"
    /\ agent' = "ready"
    /\ UNCHANGED << approved, msgId, attempts, wire, seen, delivered, crashes >>
\* <<< GAP g5

\* >>> GAP g6 (gate): the mail service handles message id; it delivers only an id it has not seen.
Deliver(id) ==
    /\ id \in wire
    /\ wire' = wire \ {id}
    /\ delivered' = IF id \in seen THEN delivered ELSE delivered + 1
    /\ seen' = seen \cup {id}
    /\ UNCHANGED << agent, approved, msgId, attempts, crashes >>
\* <<< GAP g6

\* >>> GAP g7 (gate): the waiting agent asks the service about its message id and learns it was handled.
Confirm ==
    /\ agent = "waiting"
    /\ msgId \in seen
    /\ agent' = "done"
    /\ UNCHANGED << approved, msgId, attempts, wire, seen, delivered, crashes >>
\* <<< GAP g7

\* >>> GAP g8 (gate): out of attempts, the agent tells its user it failed.
GiveUp ==
    /\ agent = "ready"
    /\ attempts = MaxAttempts
    /\ agent' = "gaveup"
    /\ UNCHANGED << approved, msgId, attempts, wire, seen, delivered, crashes >>
\* <<< GAP g8

\* >>> GAP g9 (gate): no approval has arrived and nothing was sent; the agent stops waiting and tells its user.
Abandon ==
    /\ agent = "ready"
    /\ ~approved
    /\ agent' = "gaveup"
    /\ UNCHANGED << approved, msgId, attempts, wire, seen, delivered, crashes >>
\* <<< GAP g9

\* >>> GAP g10 (gate): the agent crashes and restarts; only its memory is lost.
Crash ==
    /\ crashes < MaxCrashes
    /\ agent \in {"ready", "waiting"}
    /\ agent' = "ready"
    /\ crashes' = crashes + 1
    /\ msgId' = 0
    /\ UNCHANGED << approved, attempts, wire, seen, delivered >>
\* <<< GAP g10

\* >>> GAP g11 (gate): a finished or abandoned agent does nothing more.
Halt ==
    /\ agent \in {"done", "gaveup"}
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
\* Fairness on the agent's own steps only: its process keeps running, so a
\* step it can take does not stay possible for ever untaken. Nothing is
\* assumed of the human approver, which is why Abandon exists: an approval
\* that never comes ends the run instead of hanging it. The mail service
\* needs no fairness, because the timer and the attempt limit end every wait.
Spec ==
    /\ Init
    /\ [][Next]_vars
    /\ WF_vars(Send)
    /\ WF_vars(Timeout)
    /\ WF_vars(Confirm)
    /\ WF_vars(GiveUp)
    /\ WF_vars(Abandon)
\* <<< GAP g12

\* >>> GAP g13 (gate): your witnesses.
SentAfterCrash == agent = "done" /\ delivered = 1 /\ crashes = MaxCrashes
SentOnRetry == agent = "done" /\ delivered = 1 /\ attempts = MaxAttempts
\* <<< GAP g13
=============================================================================
