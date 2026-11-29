\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE ChargeAgent -----------------------------
(* The reference repair of the AI's booking agent. The idempotency key is
   written to a durable journal before the first send and read from it on
   every send, so a crash cannot make the agent mint a second key. The
   reviewer's Crash is kept. *)
EXTENDS Naturals

CONSTANT MaxTries   \* retry limit; 2 = one retry

Keys == 1..MaxTries

VARIABLES
    status,     \* "idle", "inflight", "confirmed", "failed"
    dedupKey,   \* idempotency key held by the agent (0 = not generated yet)
    journalKey, \* the key in the durable journal (0 = none); survives a crash
    tries,      \* attempts so far
    outbox,     \* charge requests in flight (by key)
    inbox,      \* replies in flight (by key)
    processed,  \* keys the payments API has processed
    charged     \* number of successful charges

vars == << status, dedupKey, journalKey, tries, outbox, inbox, processed, charged >>

TypeOK ==
    /\ status \in {"idle", "inflight", "confirmed", "failed"}
    /\ dedupKey \in 0..MaxTries
    /\ journalKey \in 0..MaxTries
    /\ tries \in 0..MaxTries
    /\ outbox \subseteq Keys
    /\ inbox \subseteq Keys
    /\ processed \subseteq Keys
    /\ charged \in 0..MaxTries

Init ==
    /\ status = "idle"
    /\ dedupKey = 0
    /\ journalKey = 0
    /\ tries = 0
    /\ outbox = {}
    /\ inbox = {}
    /\ processed = {}
    /\ charged = 0

\* Read the key from the journal; generate and journal it only the first time.
SubmitCharge ==
    /\ status = "idle"
    /\ tries < MaxTries
    /\ LET k == IF journalKey = 0 THEN tries + 1 ELSE journalKey
       IN  /\ dedupKey' = k
           /\ journalKey' = k
           /\ outbox' = outbox \cup {k}
    /\ tries' = tries + 1
    /\ status' = "inflight"
    /\ UNCHANGED << inbox, processed, charged >>

RequestTimedOut ==
    /\ status = "inflight"
    /\ status' = "idle"
    /\ UNCHANGED << dedupKey, journalKey, tries, outbox, inbox, processed, charged >>

\* Payments API: idempotent on the key.
ProcessCharge(k) ==
    /\ k \in outbox
    /\ outbox' = outbox \ {k}
    /\ charged' = IF k \in processed THEN charged ELSE charged + 1
    /\ processed' = processed \cup {k}
    /\ inbox' = inbox \cup {k}
    /\ UNCHANGED << status, dedupKey, journalKey, tries >>

HandleReply(k) ==
    /\ status = "inflight"
    /\ k \in inbox
    /\ inbox' = inbox \ {k}
    /\ status' = "confirmed"
    /\ UNCHANGED << dedupKey, journalKey, tries, outbox, processed, charged >>

Abandon ==
    /\ status = "idle"
    /\ tries = MaxTries
    /\ status' = "failed"
    /\ UNCHANGED << dedupKey, journalKey, tries, outbox, inbox, processed, charged >>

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
    /\ UNCHANGED << journalKey, tries, outbox, inbox, processed, charged >>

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

\* Witnesses. Without a history variable a state cannot record a crash, so
\* the crash path is witnessed by MCChargeAgent in output/.
ConfirmedAfterRetry == status = "confirmed" /\ charged = 1 /\ tries = MaxTries
Abandoned == status = "failed"
=============================================================================
