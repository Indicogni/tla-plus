\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE SilentLossBoard ----------------------------
(* The task board in the style of chapter 08: the network is the set of claims
   ever sent, and receiving one does not remove it. A claim that is never
   received has, in effect, been lost; no action says so. It abstracts away
   replies, retries and every task but one. *)
EXTENDS Naturals

CONSTANTS
    W1, W2, \* two workers; the cfg makes them model values
    NoOne   \* a model value: owner = NoOne while the task is unclaimed

Workers == {W1, W2}

VARIABLES
    ask,    \* ask[w] is "idle" or "asking"
    net,    \* every claim ever sent; nothing ever leaves this set
    owner   \* the worker who got the task, or NoOne

vars == << ask, net, owner >>

TypeOK ==
    /\ ask \in [Workers -> {"idle", "asking"}]
    /\ net \subseteq Workers
    /\ owner \in Workers \cup {NoOne}

Init ==
    /\ ask = [w \in Workers |-> "idle"]
    /\ net = {}
    /\ owner = NoOne

Request(w) ==
    /\ ask[w] = "idle"
    /\ owner = NoOne
    /\ ask' = [ask EXCEPT ![w] = "asking"]
    /\ net' = net \cup {w}
    /\ UNCHANGED owner

\* The board reads a claim. The claim stays in net: chapter 08's way of
\* allowing duplicates and loss without writing an action for either.
Receive(w) ==
    /\ w \in net
    /\ owner = NoOne
    /\ owner' = w
    /\ UNCHANGED << ask, net >>

Next ==
    \/ \E w \in Workers : Request(w)
    \/ \E w \in Workers : Receive(w)

Spec == Init /\ [][Next]_vars

\* Weak fairness on receiving: a claim that stays readable is eventually read.
WFSpec == Spec /\ \A w \in Workers : WF_vars(Receive(w))

EventuallyClaimed == (\E w \in Workers : ask[w] = "asking") ~> (owner # NoOne)

\* Witness: both workers sent a claim before the board read either.
BothInFlight == net = Workers /\ owner = NoOne
=============================================================================
