\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE Payments ------------------------------
(* An agent charges a card once for one intent, through a payments service it
   does not own. It keeps one idempotency key for the intent, in its log, and
   reuses it on every retry. Whether the service honours the key is not the
   agent's decision, so it is a constant. It abstracts away amounts, crashes
   and the network's ordering. *)
EXTENDS Naturals

CONSTANTS
    MaxAttempts,    \* sends allowed; the cfgs use 2, one retry
    ServiceDedupes  \* TRUE if the service ignores a key it has already seen

Keys == {1}         \* one intent, one key

VARIABLES
    agent,      \* "ready", "waiting", "done" or "gaveup"
    attempts,   \* sends so far
    requests,   \* keys of charge requests on their way to the service
    replies,    \* keys of replies on their way back
    seen,       \* keys the service has processed
    charges     \* how many times the card was charged

vars == << agent, attempts, requests, replies, seen, charges >>

TypeOK ==
    /\ agent \in {"ready", "waiting", "done", "gaveup"}
    /\ attempts \in 0..MaxAttempts
    /\ requests \subseteq Keys
    /\ replies \subseteq Keys
    /\ seen \subseteq Keys
    /\ charges \in 0..MaxAttempts

Init ==
    /\ agent = "ready"
    /\ attempts = 0
    /\ requests = {}
    /\ replies = {}
    /\ seen = {}
    /\ charges = 0

\* Every send carries the intent's one key.
Send ==
    /\ agent = "ready"
    /\ attempts < MaxAttempts
    /\ requests' = requests \cup {1}
    /\ attempts' = attempts + 1
    /\ agent' = "waiting"
    /\ UNCHANGED << replies, seen, charges >>

Timeout ==
    /\ agent = "waiting"
    /\ agent' = "ready"
    /\ UNCHANGED << attempts, requests, replies, seen, charges >>

\* >>> GAP g1 (core): the service takes request k off the wire and replies. It charges the card, unless it deduplicates and has seen k before.
Serve(k) ==
    /\ k \in requests
    /\ requests' = requests \ {k}
    /\ charges' = IF ServiceDedupes /\ k \in seen THEN charges ELSE charges + 1
    /\ seen' = seen \cup {k}
    /\ replies' = replies \cup {k}
    /\ UNCHANGED << agent, attempts >>
\* <<< GAP g1

Receive(k) ==
    /\ agent = "waiting"
    /\ k \in replies
    /\ replies' = replies \ {k}
    /\ agent' = "done"
    /\ UNCHANGED << attempts, requests, seen, charges >>

GiveUp ==
    /\ agent = "ready"
    /\ attempts = MaxAttempts
    /\ agent' = "gaveup"
    /\ UNCHANGED << attempts, requests, replies, seen, charges >>

Halt ==
    /\ agent \in {"done", "gaveup"}
    /\ UNCHANGED vars

Next ==
    \/ Send
    \/ Timeout
    \/ \E k \in Keys : Serve(k)
    \/ \E k \in Keys : Receive(k)
    \/ GiveUp
    \/ Halt

Spec == Init /\ [][Next]_vars

AtMostOnce == charges <= 1

\* Witness: an intent sent twice that ends with one charge and a reply. It
\* needs a world with room for a retry.
ChargedAfterRetry == agent = "done" /\ charges = 1 /\ attempts >= 2
=============================================================================
