\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE ToolEffects -----------------------------
(* One user intent, "charge this card once", carried out by an agent through
   a payment tool. A call can time out while its request is still on its way,
   and the agent may retry. Four constants say what the harness does and what
   the world does. It abstracts away amounts, the card, the network's
   ordering and how long a timeout takes. *)
EXTENDS Naturals

CONSTANTS
    MaxAttempts,    \* sends allowed for the one intent; most cfgs use 2, one
                    \* retry, the smallest number that can double-charge;
                    \* ToolEffects.noretry.cfg uses 1
    KeyStore,       \* where the agent keeps the idempotency key: "none" (a new
                    \* key on every send), "memory", or "log" (a durable log
                    \* written before the send)
    AgentCrashes,   \* TRUE if the agent process can crash and restart
    ServiceDedupes  \* TRUE if the payment service ignores a key it has seen

ASSUME
    /\ MaxAttempts \in Nat \ {0}
    /\ KeyStore \in {"none", "memory", "log"}
    /\ AgentCrashes \in BOOLEAN
    /\ ServiceDedupes \in BOOLEAN

Keys == 1..MaxAttempts  \* a fresh key for attempt n is n, so keys never repeat

VARIABLES
    agent,      \* the agent's phase: "ready", "waiting", "done" or "gaveup"
    memKey,     \* the key in the agent's memory; 0 for none; lost in a crash
    logKey,     \* the key in the durable log; 0 for none; survives a crash
    attempts,   \* sends so far, kept in the task record; survives a crash
    requests,   \* keys of charge requests on their way to the service
    replies,    \* keys of replies on their way back to the agent
    seen,       \* keys the service has processed: its dedupe table
    charges,    \* how many times the card was charged
    crashed     \* TRUE once the agent has crashed; history, for a witness

vars == << agent, memKey, logKey, attempts, requests, replies, seen, charges, crashed >>

TypeOK ==
    /\ agent \in {"ready", "waiting", "done", "gaveup"}
    /\ memKey \in 0..MaxAttempts
    /\ logKey \in 0..MaxAttempts
    /\ attempts \in 0..MaxAttempts
    /\ requests \subseteq Keys
    /\ replies \subseteq Keys
    /\ seen \subseteq Keys
    /\ charges \in 0..MaxAttempts
    /\ crashed \in BOOLEAN

Init ==
    /\ agent = "ready"
    /\ memKey = 0
    /\ logKey = 0
    /\ attempts = 0
    /\ requests = {}
    /\ replies = {}
    /\ seen = {}
    /\ charges = 0
    /\ crashed = FALSE

\* The key the next send uses: the stored one if there is one, else a new one.
KeyForSend ==
    CASE KeyStore = "log" /\ logKey # 0    -> logKey
      [] KeyStore = "memory" /\ memKey # 0 -> memKey
      [] OTHER                             -> attempts + 1

\* The agent sends a charge request. With KeyStore = "log", the key is in the
\* log before the request leaves.
Send ==
    /\ agent = "ready"
    /\ attempts < MaxAttempts
    /\ requests' = requests \cup {KeyForSend}
    /\ memKey' = IF KeyStore = "memory" THEN KeyForSend ELSE memKey
    /\ logKey' = IF KeyStore = "log" THEN KeyForSend ELSE logKey
    /\ attempts' = attempts + 1
    /\ agent' = "waiting"
    /\ UNCHANGED << replies, seen, charges, crashed >>

\* The agent stops waiting. The request may still be on its way.
Timeout ==
    /\ agent = "waiting"
    /\ agent' = "ready"
    /\ UNCHANGED << memKey, logKey, attempts, requests, replies, seen, charges, crashed >>

\* The payment service handles a request. It charges, unless it deduplicates
\* and has seen this key before. Either way it replies.
Serve(k) ==
    /\ k \in requests
    /\ requests' = requests \ {k}
    /\ charges' = IF ServiceDedupes /\ k \in seen THEN charges ELSE charges + 1
    /\ seen' = seen \cup {k}
    /\ replies' = replies \cup {k}
    /\ UNCHANGED << agent, memKey, logKey, attempts, crashed >>

\* A reply reaches the waiting agent, which records the intent as done.
Receive(k) ==
    /\ agent = "waiting"
    /\ k \in replies
    /\ replies' = replies \ {k}
    /\ agent' = "done"
    /\ UNCHANGED << memKey, logKey, attempts, requests, seen, charges, crashed >>

\* The agent crashes and restarts. Memory is gone; the log and the task
\* record are not. A finished intent stays finished.
Crash ==
    /\ AgentCrashes
    /\ agent \in {"ready", "waiting"}
    /\ agent' = "ready"
    /\ memKey' = 0
    /\ crashed' = TRUE
    /\ UNCHANGED << logKey, attempts, requests, replies, seen, charges >>

\* Out of attempts and not done: the agent reports failure to the user.
GiveUp ==
    /\ agent = "ready"
    /\ attempts = MaxAttempts
    /\ agent' = "gaveup"
    /\ UNCHANGED << memKey, logKey, attempts, requests, replies, seen, charges, crashed >>

\* A finished or abandoned intent: nothing else happens to the agent.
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

\* The requirement: one intent, at most one charge.
AtMostOnce == charges <= 1

\* Witnesses: a retry that ends in a charge and a finished intent, and a
\* crash that the agent recovers from.
ChargedAfterRetry == agent = "done" /\ charges = 1 /\ attempts = MaxAttempts
ChargedAfterCrash == agent = "done" /\ charges = 1 /\ crashed

\* Witness for the no-retry world: the agent gave up and told its user the
\* charge failed, and the card was charged anyway.
GaveUpButCharged == agent = "gaveup" /\ charges = 1
=============================================================================
