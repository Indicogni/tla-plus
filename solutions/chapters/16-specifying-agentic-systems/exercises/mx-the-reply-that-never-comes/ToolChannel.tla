\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE ToolChannel -----------------------------
(* An agent calls a remote tool over a network that can lose the request or
   the reply. The tool is a pure lookup, so asking twice is harmless. It
   abstracts away what the tool computes, and time. *)
EXTENDS Naturals

CONSTANT ToolUp     \* TRUE if the tool's server is running; ToolChannel.cfg
                    \* uses TRUE, and the course's ToolChannel.down.cfg FALSE

VARIABLES
    req,        \* TRUE while a request is on its way to the tool
    resp,       \* TRUE while a reply is on its way back
    answered,   \* TRUE once the agent has the tool's reply
    lost        \* TRUE once the network has lost something; history, for a witness

vars == << req, resp, answered, lost >>

TypeOK ==
    /\ req \in BOOLEAN
    /\ resp \in BOOLEAN
    /\ answered \in BOOLEAN
    /\ lost \in BOOLEAN

\* The agent has sent its first request.
Init ==
    /\ req = TRUE
    /\ resp = FALSE
    /\ answered = FALSE
    /\ lost = FALSE

\* The tool receives the request and sends its reply, if it is running.
Deliver ==
    /\ ToolUp
    /\ req
    /\ req' = FALSE
    /\ resp' = TRUE
    /\ UNCHANGED << answered, lost >>

LoseRequest ==
    /\ req
    /\ req' = FALSE
    /\ lost' = TRUE
    /\ UNCHANGED << resp, answered >>

LoseReply ==
    /\ resp
    /\ resp' = FALSE
    /\ lost' = TRUE
    /\ UNCHANGED << req, answered >>

Receive ==
    /\ resp
    /\ resp' = FALSE
    /\ answered' = TRUE
    /\ UNCHANGED << req, lost >>

\* >>> GAP g1 (mixed): with nothing on the wire and no answer yet, the agent sends the request again.
Resend ==
    /\ ~answered
    /\ ~req
    /\ ~resp
    /\ req' = TRUE
    /\ UNCHANGED << resp, answered, lost >>
\* <<< GAP g1

Halt ==
    /\ answered
    /\ UNCHANGED vars

Next ==
    \/ Deliver
    \/ LoseRequest
    \/ LoseReply
    \/ Receive
    \/ Resend
    \/ Halt

\* >>> GAP g2 (mixed): the behavior spec, with exactly the fairness that makes the agent get its answer despite loss.
Spec ==
    /\ Init
    /\ [][Next]_vars
    /\ WF_vars(Resend)
    /\ SF_vars(Deliver)
    /\ SF_vars(Receive)
\* <<< GAP g2

EventuallyAnswered == <>answered

\* Witness: an answer that needed a resend.
AnsweredAfterLoss == answered /\ lost
=============================================================================
