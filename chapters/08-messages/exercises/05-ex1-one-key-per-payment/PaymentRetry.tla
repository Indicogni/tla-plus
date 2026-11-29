\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE PaymentRetry -----------------------------
(* A checkout pays for orders through a payment API. Requests and replies
   travel over a set network, so either can arrive twice or never. A client
   that has no reply sends the request again. The server charges once per
   idempotency key and answers every copy. As delivered, the client makes a
   new key for every try; gap g1 is where that changes. It abstracts away amounts, card details, declines
   and timeouts: a try can be made at any moment before a reply arrives. *)
EXTENDS Naturals

CONSTANTS
    Orders,     \* the orders to pay for; the cfg uses two model values, so
                \* a rule that charges only once in total would show
    MaxTries    \* requests per order at most; the cfg uses 2: one retry

VARIABLES
    tries,      \* tries[o]: requests the client has sent for order o
    requests,   \* requests in flight, never removed: [order, key] records
    replies,    \* keys the server has answered, in flight, never removed
    charged,    \* charged[o]: how many times the server charged order o
    keysSeen,   \* keys the server has already charged for
    paid        \* orders the client holds a reply for

vars == << tries, requests, replies, charged, keysSeen, paid >>

\* The idempotency key for order o on try t.
\* >>> GAP g1 (warm-up): the idempotency key for order o on try t: one key per payment, the same on every try, and different for different orders.
Key(o, t) == << o, t >>                      \* GAP
\* <<< GAP g1

Keys == {Key(o, t) : o \in Orders, t \in 1..MaxTries}

TypeOK ==
    /\ tries \in [Orders -> 0..MaxTries]
    /\ requests \subseteq [order : Orders, key : Keys]
    /\ replies \subseteq Keys
    /\ charged \in [Orders -> Nat]
    /\ keysSeen \subseteq Keys
    /\ paid \subseteq Orders

Init ==
    /\ tries = [o \in Orders |-> 0]
    /\ requests = {}
    /\ replies = {}
    /\ charged = [o \in Orders |-> 0]
    /\ keysSeen = {}
    /\ paid = {}

\* The client sends a request for order o: the first try, or a retry because
\* no reply has arrived yet.
Request(o) ==
    /\ o \notin paid
    /\ tries[o] < MaxTries
    /\ tries' = [tries EXCEPT ![o] = @ + 1]
    /\ requests' = requests \cup {[order |-> o, key |-> Key(o, tries[o] + 1)]}
    /\ UNCHANGED << replies, charged, keysSeen, paid >>

\* The server gets a request with a key it has not seen: it charges the order
\* and replies.
Charge(r) ==
    /\ r \in requests
    /\ r.key \notin keysSeen
    /\ charged' = [charged EXCEPT ![r.order] = @ + 1]
    /\ keysSeen' = keysSeen \cup {r.key}
    /\ replies' = replies \cup {r.key}
    /\ UNCHANGED << tries, requests, paid >>

\* The server gets a request with a key it has seen: it charges nothing and
\* answers again. That reply is already in the set, so nothing changes.
Replay(r) ==
    /\ r \in requests
    /\ r.key \in keysSeen
    /\ replies' = replies \cup {r.key}
    /\ UNCHANGED << tries, requests, charged, keysSeen, paid >>

\* The client gets a reply to one of its tries for order o.
GetReply(o) ==
    /\ \E t \in 1..tries[o] : Key(o, t) \in replies
    /\ paid' = paid \cup {o}
    /\ UNCHANGED << tries, requests, replies, charged, keysSeen >>

Next ==
    \/ \E o \in Orders : Request(o)
    \/ \E r \in [order : Orders, key : Keys] : Charge(r)
    \/ \E r \in [order : Orders, key : Keys] : Replay(r)
    \/ \E o \in Orders : GetReply(o)

Spec == Init /\ [][Next]_vars

\* The requirement: no order is charged twice.
NoDoubleCharge == \A o \in Orders : charged[o] <= 1

\* And the client never believes an order is paid that was never charged.
PaidMeansCharged == \A o \in paid : charged[o] > 0

\* Witnesses: an order retried and then paid, and every order paid.
PaidAfterRetry == \E o \in Orders : o \in paid /\ tries[o] = MaxTries
AllPaid == paid = Orders
=============================================================================
