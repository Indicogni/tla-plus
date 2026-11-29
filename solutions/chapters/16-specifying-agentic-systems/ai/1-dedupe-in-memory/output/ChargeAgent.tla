\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE ChargeAgent -----------------------------
(* Booking agent: charges the deposit for one reservation through the
   payments API. Retries on timeout. Deduplication: the agent generates an
   idempotency key on the first attempt, keeps it, and sends the same key on
   every retry; the payments API ignores a key it has already processed. *)
EXTENDS Naturals

CONSTANT MaxTries   \* retry limit; 2 = one retry

Keys == 1..MaxTries

VARIABLES
    status,     \* "idle", "inflight", "confirmed", "failed"
    dedupKey,   \* idempotency key held by the agent (0 = not generated yet)
    tries,      \* attempts so far
    outbox,     \* charge requests in flight (by key)
    inbox,      \* replies in flight (by key)
    processed,  \* keys the payments API has processed
    charged     \* number of successful charges

vars == << status, dedupKey, tries, outbox, inbox, processed, charged >>

TypeOK ==
    /\ status \in {"idle", "inflight", "confirmed", "failed"}
    /\ dedupKey \in 0..MaxTries
    /\ tries \in 0..MaxTries
    /\ outbox \subseteq Keys
    /\ inbox \subseteq Keys
    /\ processed \subseteq Keys
    /\ charged \in 0..MaxTries

Init ==
    /\ status = "idle"
    /\ dedupKey = 0
    /\ tries = 0
    /\ outbox = {}
    /\ inbox = {}
    /\ processed = {}
    /\ charged = 0

\* Generate the key once, then reuse it on every retry.
SubmitCharge ==
    /\ status = "idle"
    /\ tries < MaxTries
    /\ LET k == IF dedupKey = 0 THEN tries + 1 ELSE dedupKey
       IN  /\ dedupKey' = k
           /\ outbox' = outbox \cup {k}
    /\ tries' = tries + 1
    /\ status' = "inflight"
    /\ UNCHANGED << inbox, processed, charged >>

RequestTimedOut ==
    /\ status = "inflight"
    /\ status' = "idle"
    /\ UNCHANGED << dedupKey, tries, outbox, inbox, processed, charged >>

\* Payments API: idempotent on the key.
ProcessCharge(k) ==
    /\ k \in outbox
    /\ outbox' = outbox \ {k}
    /\ charged' = IF k \in processed THEN charged ELSE charged + 1
    /\ processed' = processed \cup {k}
    /\ inbox' = inbox \cup {k}
    /\ UNCHANGED << status, dedupKey, tries >>

HandleReply(k) ==
    /\ status = "inflight"
    /\ k \in inbox
    /\ inbox' = inbox \ {k}
    /\ status' = "confirmed"
    /\ UNCHANGED << dedupKey, tries, outbox, processed, charged >>

Abandon ==
    /\ status = "idle"
    /\ tries = MaxTries
    /\ status' = "failed"
    /\ UNCHANGED << dedupKey, tries, outbox, inbox, processed, charged >>

Idle ==
    /\ status \in {"confirmed", "failed"}
    /\ UNCHANGED vars

\* Added by the reviewer: the agent process crashes and restarts. Its memory,
\* and the key in it, is gone; the task record (tries), the network and the
\* payments API are not affected.
Crash ==
    /\ status \in {"idle", "inflight"}
    /\ status' = "idle"
    /\ dedupKey' = 0
    /\ UNCHANGED << tries, outbox, inbox, processed, charged >>

Next ==
    \/ SubmitCharge
    \/ RequestTimedOut
    \/ \E k \in Keys : ProcessCharge(k)
    \/ \E k \in Keys : HandleReply(k)
    \/ Abandon
    \/ Idle
    \/ Crash

Spec == Init /\ [][Next]_vars

\* The requirement: one reservation, at most one deposit charge.
AtMostOnce == charged <= 1

\* Witnesses.
ConfirmedAfterRetry == status = "confirmed" /\ charged = 1 /\ tries = MaxTries
Abandoned == status = "failed"
=============================================================================
