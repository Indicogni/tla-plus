\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE LoyaltyPoints ----------------------------
(* A coffee chain's tills report each purchase to a loyalty service, which
   awards a stamp per purchase. The network between them is a set of
   messages: it can deliver a message more than once, in any order, or
   never. The service drops a message whose purchase id is the same as the
   last one it handled. Abstracted away: customers, amounts, and how many
   stamps buy a free coffee. *)
EXTENDS Naturals, Sequences

CONSTANTS
    Purchases,  \* purchase ids, as model values; the cfg uses {u1, u2}, the
                \* fewest for which "the last id" and "every id" differ
    NoId        \* a model value: the service has handled nothing yet

VARIABLES
    net,        \* the set of purchase messages ever sent
    lastId,     \* the purchase id of the last message the service handled
    stamps      \* the service's ledger: the purchase id of every stamp
                \* awarded, oldest first

vars == << net, lastId, stamps >>

TypeOK ==
    /\ net \subseteq [id : Purchases]
    /\ lastId \in Purchases \cup {NoId}
    /\ stamps \in Seq(Purchases)

Init ==
    /\ net = {}
    /\ lastId = NoId
    /\ stamps = << >>

\* A till reports a purchase, once.
Report(u) ==
    /\ [id |-> u] \notin net
    /\ net' = net \cup {[id |-> u]}
    /\ UNCHANGED << lastId, stamps >>

\* The service receives the message for purchase u. It skips a repeat of
\* the message it handled last; otherwise it awards a stamp.
Award(u) ==
    /\ [id |-> u] \in net
    /\ u # lastId
    /\ stamps' = Append(stamps, u)
    /\ lastId' = u
    /\ UNCHANGED net

Next ==
    \/ \E u \in Purchases : Report(u)
    \/ \E u \in Purchases : Award(u)

Spec == Init /\ [][Next]_vars

\* The chain's rule: each purchase earns at most one stamp.
OneStampPerPurchase ==
    \A i, j \in 1..Len(stamps) : i # j => stamps[i] # stamps[j]
=============================================================================
