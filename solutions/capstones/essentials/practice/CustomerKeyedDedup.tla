\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE CustomerKeyedDedup -----------------------
(* Mutant 2 of PaidWebhook: the dedup table is keyed by customer, not by
   event, and both orders belong to the same customer. Once any event is in
   the table, every later event looks like a repeat: it is acknowledged and
   not credited. Everything else is PaidWebhook, unchanged. *)
EXTENDS Naturals

CONSTANT
    Orders  \* the orders that get paid; the cfg uses two model values, the
            \* smallest set in which a dedup table keyed by the wrong thing
            \* can mistake one order for another

VARIABLES
    paid,     \* orders the customer has paid, as the provider records it
    hooks,    \* orders whose "paid" event is in flight to the shop
    acks,     \* orders whose acknowledgement is in flight to the provider
    acked,    \* orders the provider has seen acknowledged: it stops retrying
    seen,     \* the shop's dedup table: event ids it has handled
    credits   \* credits[o]: how many times the shop's ledger credited order o

vars == << paid, hooks, acks, acked, seen, credits >>

TypeOK ==
    /\ paid \subseteq Orders
    /\ hooks \subseteq Orders
    /\ acks \subseteq Orders
    /\ acked \subseteq Orders
    /\ seen \subseteq Orders
    /\ credits \in [Orders -> Nat]

Init ==
    /\ paid = {}
    /\ hooks = {}
    /\ acks = {}
    /\ acked = {}
    /\ seen = {}
    /\ credits = [o \in Orders |-> 0]

Pay(o) ==
    /\ o \notin paid
    /\ paid' = paid \cup {o}
    /\ hooks' = hooks \cup {o}
    /\ UNCHANGED << acks, acked, seen, credits >>

\* A set holds one copy of each event, so a retry while a copy is still in
\* flight would change nothing; the guard leaves that step out.
Retry(o) ==
    /\ o \in paid
    /\ o \notin acked
    /\ o \notin hooks
    /\ hooks' = hooks \cup {o}
    /\ UNCHANGED << paid, acks, acked, seen, credits >>

Handle(o) ==
    /\ o \in hooks
    /\ hooks' = hooks \ {o}
    /\ credits' = IF seen # {} THEN credits      \* MUTANT: was o \in seen
                  ELSE [credits EXCEPT ![o] = @ + 1]
    /\ seen' = seen \cup {o}
    /\ acks' = acks \cup {o}
    /\ UNCHANGED << paid, acked >>

LoseHook(o) ==
    /\ o \in hooks
    /\ hooks' = hooks \ {o}
    /\ UNCHANGED << paid, acks, acked, seen, credits >>

LoseAck(o) ==
    /\ o \in acks
    /\ acks' = acks \ {o}
    /\ UNCHANGED << paid, hooks, acked, seen, credits >>

GetAck(o) ==
    /\ o \in acks
    /\ acks' = acks \ {o}
    /\ acked' = acked \cup {o}
    /\ UNCHANGED << paid, hooks, seen, credits >>

\* Without this step a finished run and a stuck run look the same to TLC's
\* deadlock check. With it, a deadlock report means a real stuck state.
Settled ==
    /\ paid = Orders
    /\ acked = Orders
    /\ hooks = {}
    /\ acks = {}
    /\ UNCHANGED vars

Next ==
    \/ \E o \in Orders : Pay(o)
    \/ \E o \in Orders : Retry(o)
    \/ \E o \in Orders : Handle(o)
    \/ \E o \in Orders : LoseHook(o)
    \/ \E o \in Orders : LoseAck(o)
    \/ \E o \in Orders : GetAck(o)
    \/ Settled

Spec == Init /\ [][Next]_vars

\* The retry timer: a paid, unacknowledged order with no event in flight
\* stays retryable until the timer fires, so weak fairness is enough.
\* The network: an event can be lost each time, so Handle(o) is enabled on
\* and off. Weak fairness would allow "lost every time"; strong fairness says
\* an event that keeps being offered is handled at last. That is an
\* assumption about the network, not something the shop's code can enforce.
\* Nothing is fair to the customer (Pay) or to loss.
FairSpec ==
    /\ Spec
    /\ \A o \in Orders : WF_vars(Retry(o))
    /\ \A o \in Orders : SF_vars(Handle(o))
=============================================================================
