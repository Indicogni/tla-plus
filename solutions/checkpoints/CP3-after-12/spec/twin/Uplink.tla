\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------------- MODULE Uplink ---------------------------------
(* One command from a ground station to a spacecraft over a radio link that
   loses packets and delivers the survivors in any order. It abstracts away
   what the command does, orbits, pass windows and clocks: the station may
   repeat the command at any moment, and the craft carries out whatever
   command packet reaches it. The command is idempotent: carrying the same
   command out twice is harmless, which is what lets the station repeat it. *)

\* The two kinds of packet on the link.
Packets == {"cmd", "reply"}

VARIABLES
    station,    \* the ground station: "idle", "sending" or "confirmed"
    craft,      \* the spacecraft: "waiting" or "done"
    link        \* the set of packets in flight: a command, a reply, both, or none

vars == << station, craft, link >>

\* >>> GAP g1 (checkpoint): the type of each variable.
TypeOK ==
    /\ station \in {"idle", "sending", "confirmed"}
    /\ craft \in {"waiting", "done"}
    /\ link \subseteq Packets
\* <<< GAP g1

\* >>> GAP g2 (checkpoint): the station is idle, the craft waiting, the link empty.
Init ==
    /\ station = "idle"
    /\ craft = "waiting"
    /\ link = {}
\* <<< GAP g2

\* >>> GAP g3 (checkpoint): an operator issues the command: the station starts sending and transmits it.
Issue ==
    /\ station = "idle"
    /\ station' = "sending"
    /\ link' = link \cup {"cmd"}
    /\ UNCHANGED craft
\* <<< GAP g3

\* >>> GAP g4 (checkpoint): while it is sending, the station may transmit the command again. It cannot see the link.
Repeat ==
    /\ station = "sending"
    /\ link' = link \cup {"cmd"}
    /\ UNCHANGED << station, craft >>
\* <<< GAP g4

\* >>> GAP g5 (checkpoint): a command packet reaches the craft; it carries the command out and replies.
Execute ==
    /\ "cmd" \in link
    /\ craft' = "done"
    /\ link' = (link \ {"cmd"}) \cup {"reply"}
    /\ UNCHANGED station
\* <<< GAP g5

\* >>> GAP g6 (checkpoint): a reply reaches a station that is still sending; the command is confirmed.
Confirm ==
    /\ "reply" \in link
    /\ station = "sending"
    /\ station' = "confirmed"
    /\ link' = link \ {"reply"}
    /\ UNCHANGED craft
\* <<< GAP g6

\* >>> GAP g7 (checkpoint): the link loses packet p.
Drop(p) ==
    /\ p \in link
    /\ link' = link \ {p}
    /\ UNCHANGED << station, craft >>
\* <<< GAP g7

Next ==
    \/ Issue
    \/ Repeat
    \/ Execute
    \/ Confirm
    \/ \E p \in Packets : Drop(p)

\* >>> GAP g8 (checkpoint): the behavior spec, with a minimal fairness that gets every command confirmed: no condition you cannot attribute to a real mechanism. Put no fairness on dropping.
\* Each fairness condition, and the mechanism it stands for:
\* - Repeat, weak: while the command is unconfirmed and no command packet
\*   is in flight, a Repeat step stays possible until one happens or a
\*   reply confirms the command. That is the station's retry timer. With
\*   a command packet in flight, Repeat changes nothing, so weak fairness
\*   does not ask for it.
\* - Execute and Confirm, strong: Drop can take the packet away again and
\*   again, so each is enabled only now and then, and weak fairness would
\*   let the radio win every race. Strong fairness on a receive is the
\*   fair-loss assumption, written on the receive step: a packet sent
\*   again and again is not lost every time. On Execute it also assumes
\*   that the craft acts on every command packet that reaches it.
\* - Issue: none. Nothing promises a command. Drop: none. Dropping is
\*   allowed, never owed.
\* These are assumptions about the radio and the craft, not facts about
\* the design. A craft out of contact for good, or one that has failed,
\* breaks them. What a pass says: TLC found no violation of Liveness in
\* this one-command model, under these fairness assumptions.
Spec ==
    /\ Init
    /\ [][Next]_vars
    /\ WF_vars(Repeat)
    /\ SF_vars(Execute)
    /\ SF_vars(Confirm)
\* <<< GAP g8

\* The witness your cfg must reach: the command was confirmed.
Confirmed == station = "confirmed"
=============================================================================
