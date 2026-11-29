\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE PingSet --------------------------------
(* A monitor sends the same message, "ping", a few times; a server counts the
   pings it receives. The network is a set, and the receive step takes the
   message out of it. It abstracts away timing, replies and what a ping is
   for. *)
EXTENDS Naturals, FiniteSets

CONSTANT Pings  \* pings the monitor sends; the cfg uses 2, the fewest that
                \* can be in flight together

VARIABLES
    sent,       \* pings sent so far
    msgs,       \* messages in flight: the network, a set
    received    \* pings the server has counted

vars == << sent, msgs, received >>

TypeOK ==
    /\ sent \in 0..Pings
    /\ msgs \subseteq {"ping"}
    /\ received \in 0..Pings

Init ==
    /\ sent = 0
    /\ msgs = {}
    /\ received = 0

Send ==
    /\ sent < Pings
    /\ sent' = sent + 1
    /\ msgs' = msgs \cup {"ping"}
    /\ UNCHANGED received

Receive ==
    /\ "ping" \in msgs
    /\ msgs' = msgs \ {"ping"}
    /\ received' = received + 1
    /\ UNCHANGED sent

\* Every ping is out and nothing is in flight: the last state repeats.
Finished ==
    /\ sent = Pings
    /\ msgs = {}
    /\ UNCHANGED vars

Next ==
    \/ Send
    \/ Receive
    \/ Finished

Spec == Init /\ [][Next]_vars

\* Every ping sent is either counted or still in flight: none vanishes.
NoVanishing == sent = received + Cardinality(msgs)

\* Witness: the server counts every ping.
AllReceived == received = Pings
=============================================================================
