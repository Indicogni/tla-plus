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
TypeOK == TRUE                               \* GAP
\* <<< GAP g1

\* >>> GAP g2 (checkpoint): the station is idle, the craft waiting, the link empty.
Init == FALSE                                \* GAP
\* <<< GAP g2

\* >>> GAP g3 (checkpoint): an operator issues the command: the station starts sending and transmits it.
Issue == FALSE                               \* GAP
\* <<< GAP g3

\* >>> GAP g4 (checkpoint): while it is sending, the station may transmit the command again. It cannot see the link.
Repeat == FALSE                              \* GAP
\* <<< GAP g4

\* >>> GAP g5 (checkpoint): a command packet reaches the craft; it carries the command out and replies.
Execute == FALSE                             \* GAP
\* <<< GAP g5

\* >>> GAP g6 (checkpoint): a reply reaches a station that is still sending; the command is confirmed.
Confirm == FALSE                             \* GAP
\* <<< GAP g6

\* >>> GAP g7 (checkpoint): the link loses packet p.
Drop(p) == FALSE                             \* GAP
\* <<< GAP g7

Next ==
    \/ Issue
    \/ Repeat
    \/ Execute
    \/ Confirm
    \/ \E p \in Packets : Drop(p)

\* >>> GAP g8 (checkpoint): the behavior spec, with a minimal fairness that gets every command confirmed: no condition you cannot attribute to a real mechanism. Put no fairness on dropping.
Spec == Init /\ [][Next]_vars               \* GAP
\* <<< GAP g8

\* The witness your cfg must reach: the command was confirmed.
Confirmed == station = "confirmed"
=============================================================================
