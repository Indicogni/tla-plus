\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE Notifier -------------------------------
(* At-least-once push notifications. The server sends each notification to
   a phone and keeps resending it until the phone acknowledges it. Both
   directions travel over a network that may lose, duplicate and reorder. The
   phone displays each notification once, however many copies arrive. It
   abstracts away notification contents, timing, and every other phone. *)
EXTENDS Naturals

CONSTANT Notes  \* the notifications to deliver; the grader uses {n1, n2},
                \* so two can be in flight at once and arrive in either order

VARIABLES
    unacked,    \* notifications the server still resends
    net,        \* notifications in flight to the phone
    acks,       \* acknowledgements in flight to the server
    seen,       \* notifications the phone has recorded as displayed
    shown       \* shown[n]: how many times the phone displayed n

vars == << unacked, net, acks, seen, shown >>

\* >>> GAP g1 (gate): every variable's type: four sets of notifications, and shown maps each notification to a count.
TypeOK == TRUE                               \* GAP
\* <<< GAP g1

\* >>> GAP g2 (gate): the server has every notification to send; nothing is in flight; the phone has displayed nothing.
Init == FALSE                                \* GAP
\* <<< GAP g2

\* >>> GAP g3 (gate): the server (re)sends notification n, as long as n is not acknowledged.
Send(n) == FALSE                             \* GAP
\* <<< GAP g3

\* >>> GAP g4 (gate): a copy of n reaches the phone for the first time: display it, record it, acknowledge it.
Deliver(n) == FALSE                          \* GAP
\* <<< GAP g4

\* >>> GAP g5 (gate): a copy of n reaches the phone after n was displayed: acknowledge it again, display nothing.
Redeliver(n) == FALSE                        \* GAP
\* <<< GAP g5

\* >>> GAP g6 (gate): an acknowledgement of n reaches the server: it stops resending n.
HandleAck(n) == FALSE                        \* GAP
\* <<< GAP g6

\* The server has nothing left to resend: the last state repeats. This keeps
\* TLC from calling the designed end a deadlock, without leaning on a resend
\* or a re-acknowledgement that changes nothing.
Finished ==
    /\ unacked = {}
    /\ UNCHANGED vars

Next ==
    \/ \E n \in Notes : Send(n)
    \/ \E n \in Notes : Deliver(n)
    \/ \E n \in Notes : Redeliver(n)
    \/ \E n \in Notes : HandleAck(n)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* The witness your cfg must reach: every notification displayed.
AllShown == \A n \in Notes : shown[n] > 0
=============================================================================
