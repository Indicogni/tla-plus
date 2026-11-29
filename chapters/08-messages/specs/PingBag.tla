\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE PingBag --------------------------------
(* PingSet with the network as a bag instead of a set: a bag, or multiset,
   remembers how many copies of each element it holds. It abstracts away
   timing, replies and what a ping is for. *)
EXTENDS Naturals, Bags

CONSTANT Pings  \* pings the monitor sends; the cfg uses 2, the fewest that
                \* can be in flight together

VARIABLES
    sent,       \* pings sent so far
    msgs,       \* messages in flight: the network, a bag
    received    \* pings the server has counted

vars == << sent, msgs, received >>

TypeOK ==
    /\ sent \in 0..Pings
    /\ IsABag(msgs)
    /\ BagToSet(msgs) \subseteq {"ping"}
    /\ received \in 0..Pings

Init ==
    /\ sent = 0
    /\ msgs = EmptyBag
    /\ received = 0

\* (+) adds bags: one more copy of "ping".
Send ==
    /\ sent < Pings
    /\ sent' = sent + 1
    /\ msgs' = msgs (+) SetToBag({"ping"})
    /\ UNCHANGED received

\* (-) subtracts bags: one copy of "ping" fewer.
Receive ==
    /\ CopiesIn("ping", msgs) > 0
    /\ msgs' = msgs (-) SetToBag({"ping"})
    /\ received' = received + 1
    /\ UNCHANGED sent

\* Every ping is out and nothing is in flight: the last state repeats.
Finished ==
    /\ sent = Pings
    /\ msgs = EmptyBag
    /\ UNCHANGED vars

Next ==
    \/ Send
    \/ Receive
    \/ Finished

Spec == Init /\ [][Next]_vars

\* Every ping sent is either counted or still in flight: none vanishes.
NoVanishing == sent = received + BagCardinality(msgs)

\* Witnesses: two copies in flight at once, and every ping counted.
TwoCopies == CopiesIn("ping", msgs) = 2
AllReceived == received = Pings
=============================================================================
