\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE WalletFixA ------------------------------
(* Wallet, repaired by session A. The server records the request id when it
   charges, and answers a repeated id from that record without charging
   again. The client, the network and the properties are unchanged. *)
EXTENDS Naturals

CONSTANT MaxAttempts    \* the cfg uses 2: one retry, which is all it takes
                        \* for a second request message to reach the server

VARIABLES
    client,     \* "idle", "waiting", "timedout", "done" or "failed"
    reqs,       \* request messages in flight to the server
    reps,       \* reply messages in flight to the client
    charges,    \* how many times the server has charged the wallet
    attempts,   \* request messages the client has sent
    seen        \* the server has already processed this request id

vars == << client, reqs, reps, charges, attempts, seen >>

TypeOK ==
    /\ client \in {"idle", "waiting", "timedout", "done", "failed"}
    /\ reqs \in 0..MaxAttempts
    /\ reps \in 0..MaxAttempts
    /\ charges \in 0..MaxAttempts
    /\ attempts \in 0..MaxAttempts
    /\ seen \in BOOLEAN

Init ==
    /\ client = "idle"
    /\ reqs = 0
    /\ reps = 0
    /\ charges = 0
    /\ attempts = 0
    /\ seen = FALSE

\* The client sends the payment request.
Send ==
    /\ client = "idle"
    /\ client' = "waiting"
    /\ reqs' = reqs + 1
    /\ attempts' = 1
    /\ UNCHANGED << reps, charges, seen >>

\* The server receives a request it has not seen, charges and replies.
Charge ==
    /\ reqs > 0
    /\ ~seen
    /\ reqs' = reqs - 1
    /\ charges' = charges + 1
    /\ reps' = reps + 1
    /\ seen' = TRUE
    /\ UNCHANGED << client, attempts >>

\* The server receives a request id it has seen: reply, do not charge.
Replay ==
    /\ reqs > 0
    /\ seen
    /\ reqs' = reqs - 1
    /\ reps' = reps + 1
    /\ UNCHANGED << client, charges, attempts, seen >>

\* The client receives a reply.
Receive ==
    /\ reps > 0
    /\ client = "waiting"
    /\ reps' = reps - 1
    /\ client' = "done"
    /\ UNCHANGED << reqs, charges, attempts, seen >>

\* The network loses a request.
LoseRequest ==
    /\ reqs > 0
    /\ reqs' = reqs - 1
    /\ UNCHANGED << client, reps, charges, attempts, seen >>

\* The network loses a reply.
LoseReply ==
    /\ reps > 0
    /\ reps' = reps - 1
    /\ UNCHANGED << client, reqs, charges, attempts, seen >>

\* The client stops waiting. A slow reply looks exactly like a lost one.
Timeout ==
    /\ client = "waiting"
    /\ client' = "timedout"
    /\ UNCHANGED << reqs, reps, charges, attempts, seen >>

\* The client sends the same request again.
Retry ==
    /\ client = "timedout"
    /\ attempts < MaxAttempts
    /\ client' = "waiting"
    /\ reqs' = reqs + 1
    /\ attempts' = attempts + 1
    /\ UNCHANGED << reps, charges, seen >>

\* The client has used every attempt and reports a failure.
GiveUp ==
    /\ client = "timedout"
    /\ attempts = MaxAttempts
    /\ client' = "failed"
    /\ UNCHANGED << reqs, reps, charges, attempts, seen >>

\* The exchange is over: the client has an answer and nothing is in flight.
Finished ==
    /\ client \in {"done", "failed"}
    /\ reqs = 0
    /\ reps = 0
    /\ UNCHANGED vars

Next ==
    \/ Send
    \/ Charge
    \/ Replay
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
