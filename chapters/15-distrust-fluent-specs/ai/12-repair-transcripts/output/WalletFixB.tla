\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE WalletFixB -------------------------------
(* Wallet, repaired by session B. The provider delivers the reply to every
   charge, and the client SDK times out only when nothing is in flight, so
   the model now says both. The server and the properties are unchanged. *)
EXTENDS Naturals

CONSTANT MaxAttempts    \* the cfg uses 2: one retry, which is all it takes
                        \* for a second request message to reach the server

VARIABLES
    client,     \* "idle", "waiting", "timedout", "done" or "failed"
    reqs,       \* request messages in flight to the server
    reps,       \* reply messages in flight to the client
    charges,    \* how many times the server has charged the wallet
    attempts    \* request messages the client has sent

vars == << client, reqs, reps, charges, attempts >>

TypeOK ==
    /\ client \in {"idle", "waiting", "timedout", "done", "failed"}
    /\ reqs \in 0..MaxAttempts
    /\ reps \in 0..MaxAttempts
    /\ charges \in 0..MaxAttempts
    /\ attempts \in 0..MaxAttempts

Init ==
    /\ client = "idle"
    /\ reqs = 0
    /\ reps = 0
    /\ charges = 0
    /\ attempts = 0

\* The client sends the payment request.
Send ==
    /\ client = "idle"
    /\ client' = "waiting"
    /\ reqs' = reqs + 1
    /\ attempts' = 1
    /\ UNCHANGED << reps, charges >>

\* The server receives a request, charges the wallet and replies.
Charge ==
    /\ reqs > 0
    /\ reqs' = reqs - 1
    /\ charges' = charges + 1
    /\ reps' = reps + 1
    /\ UNCHANGED << client, attempts >>

\* The client receives a reply.
Receive ==
    /\ reps > 0
    /\ client = "waiting"
    /\ reps' = reps - 1
    /\ client' = "done"
    /\ UNCHANGED << reqs, charges, attempts >>

\* The network loses a request.
LoseRequest ==
    /\ reqs > 0
    /\ reqs' = reqs - 1
    /\ UNCHANGED << client, reps, charges, attempts >>

\* The network loses a reply. The provider guarantees delivery of the reply
\* to a successful charge, so only a reply without a charge can be lost.
LoseReply ==
    /\ reps > 0
    /\ charges = 0
    /\ reps' = reps - 1
    /\ UNCHANGED << client, reqs, charges, attempts >>

\* The client stops waiting. The SDK times out only on a dropped
\* connection, that is, when nothing is in flight.
Timeout ==
    /\ client = "waiting"
    /\ reqs = 0
    /\ reps = 0
    /\ client' = "timedout"
    /\ UNCHANGED << reqs, reps, charges, attempts >>

\* The client sends the same request again.
Retry ==
    /\ client = "timedout"
    /\ attempts < MaxAttempts
    /\ client' = "waiting"
    /\ reqs' = reqs + 1
    /\ attempts' = attempts + 1
    /\ UNCHANGED << reps, charges >>

\* The client has used every attempt and reports a failure.
GiveUp ==
    /\ client = "timedout"
    /\ attempts = MaxAttempts
    /\ client' = "failed"
    /\ UNCHANGED << reqs, reps, charges, attempts >>

\* The exchange is over: the client has an answer and nothing is in flight.
Finished ==
    /\ client \in {"done", "failed"}
    /\ reqs = 0
    /\ reps = 0
    /\ UNCHANGED vars

Next ==
    \/ Send
    \/ Charge
    \/ Receive
    \/ LoseRequest
    \/ LoseReply
    \/ Timeout
    \/ Retry
    \/ GiveUp
    \/ Finished

Spec == Init /\ [][Next]_vars

\* Copied from WalletProps.tla for this comparison, unchanged.
NoDoubleSpend == charges <= 1

\* Witnesses: the client retried and still got its answer, and the server
\* answered two copies of the request while charging once.
RetryServed == attempts = MaxAttempts /\ client = "done"
DuplicateAbsorbed == reps = 2 /\ charges = 1
=============================================================================
