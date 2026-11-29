\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE MCLossyFifoAnyOrder -------------------------
(* The course's check of your OrderKept. Your channel, plus a receive step
   that may take a message from any position once the first message has
   arrived: a channel that reorders, but never at the start of got. An
   OrderKept that says what the requirement says, for every position of got,
   must fail here. Leave this file as it is. *)
EXTENDS LossyFifo

\* After the first receive, the receiver takes the message at position i,
\* wherever it is.
ReceiveAny(i) ==
    /\ got # << >>
    /\ i \in 1..Len(chan)
    /\ got' = Append(got, chan[i])
    /\ chan' = Drop(chan, i)
    /\ UNCHANGED << sent, dups >>

AnyOrderSpec == Init /\ [][Next \/ \E i \in 1..Cap : ReceiveAny(i)]_vars
=============================================================================
