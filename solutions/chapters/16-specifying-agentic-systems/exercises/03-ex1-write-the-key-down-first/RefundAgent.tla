\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE RefundAgent -----------------------------
(* A support agent issues one refund through a payments tool. A call can time
   out while its request is still on its way, and the agent retries. The
   agent can crash and restart. The payments service ignores a key it has
   seen, including the keys of earlier refunds for other customers. It
   abstracts away amounts, accounts and the network's ordering. *)
EXTENDS Naturals

CONSTANTS
    MaxAttempts,    \* sends allowed; the cfgs use 2, one retry
    KeyBase         \* keys 1..KeyBase belong to earlier refunds, which the
                    \* service has already processed; RefundAgent.cfg uses 0

\* Every key this model can use. A fresh key for attempt n is KeyBase + n.
Keys == 1..(KeyBase + MaxAttempts)

VARIABLES
    agent,      \* "ready", "waiting", "done" or "gaveup"
    memKey,     \* the key the agent holds in memory; 0 for none; lost in a crash
    logKey,     \* the key in the agent's durable log; 0 for none; survives a crash
    attempts,   \* sends so far, in the task record; survives a crash
    requests,   \* keys of refund requests on their way to the service
    replies,    \* keys of replies on their way back
    seen,       \* keys the service has processed
    refunds,    \* refunds actually paid out
    crashed     \* TRUE once the agent has crashed; history, for a witness

vars == << agent, memKey, logKey, attempts, requests, replies, seen, refunds, crashed >>

TypeOK ==
    /\ agent \in {"ready", "waiting", "done", "gaveup"}
    /\ memKey \in 0..(KeyBase + MaxAttempts)
    /\ logKey \in 0..(KeyBase + MaxAttempts)
    /\ attempts \in 0..MaxAttempts
    /\ requests \subseteq Keys
    /\ replies \subseteq Keys
    /\ seen \subseteq Keys
    /\ refunds \in 0..MaxAttempts
    /\ crashed \in BOOLEAN

Init ==
    /\ agent = "ready"
    /\ memKey = 0
    /\ logKey = 0
    /\ attempts = 0
    /\ requests = {}
    /\ replies = {}
    /\ seen = 1..KeyBase
    /\ refunds = 0
    /\ crashed = FALSE

\* >>> GAP g1 (warm-up): the key for the next send. Reuse a key that survives a crash if there is one; otherwise mint a fresh one.
KeyForSend == IF logKey # 0 THEN logKey ELSE KeyBase + attempts + 1
\* <<< GAP g1

\* The agent records the key in memory and in its log, then sends.
Send ==
    /\ agent = "ready"
    /\ attempts < MaxAttempts
    /\ requests' = requests \cup {KeyForSend}
    /\ memKey' = KeyForSend
    /\ logKey' = KeyForSend
    /\ attempts' = attempts + 1
    /\ agent' = "waiting"
    /\ UNCHANGED << replies, seen, refunds, crashed >>

Timeout ==
    /\ agent = "waiting"
    /\ agent' = "ready"
    /\ UNCHANGED << memKey, logKey, attempts, requests, replies, seen, refunds, crashed >>

\* The service refunds a key it has not seen, and replies either way.
Serve(k) ==
    /\ k \in requests
    /\ requests' = requests \ {k}
    /\ refunds' = IF k \in seen THEN refunds ELSE refunds + 1
    /\ seen' = seen \cup {k}
    /\ replies' = replies \cup {k}
    /\ UNCHANGED << agent, memKey, logKey, attempts, crashed >>

Receive(k) ==
    /\ agent = "waiting"
    /\ k \in replies
    /\ replies' = replies \ {k}
    /\ agent' = "done"
    /\ UNCHANGED << memKey, logKey, attempts, requests, seen, refunds, crashed >>

Crash ==
    /\ agent \in {"ready", "waiting"}
    /\ agent' = "ready"
    /\ memKey' = 0
    /\ crashed' = TRUE
    /\ UNCHANGED << logKey, attempts, requests, replies, seen, refunds >>

GiveUp ==
    /\ agent = "ready"
    /\ attempts = MaxAttempts
    /\ agent' = "gaveup"
    /\ UNCHANGED << memKey, logKey, attempts, requests, replies, seen, refunds, crashed >>

Halt ==
    /\ agent \in {"done", "gaveup"}
    /\ UNCHANGED vars

Next ==
    \/ Send
    \/ Timeout
    \/ \E k \in Keys : Serve(k)
    \/ \E k \in Keys : Receive(k)
    \/ Crash
    \/ GiveUp
    \/ Halt

Spec == Init /\ [][Next]_vars

AtMostOnce == refunds <= 1

RefundedAfterRetry == agent = "done" /\ refunds = 1 /\ attempts = MaxAttempts
RefundedAfterCrash == agent = "done" /\ refunds = 1 /\ crashed
=============================================================================
