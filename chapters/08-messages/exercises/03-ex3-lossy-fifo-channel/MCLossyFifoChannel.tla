\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE MCLossyFifoChannel -------------------------
(* The course's check of your channel itself. It never holds more than Cap
   messages, it hands messages over in the order they were sent, and it can
   lose a message that is not at the front: one sent after another that is
   still in flight. The order check is the course's own, so it holds whatever
   your cfg names. Leave this file as it is. *)
EXTENDS LossyFifo

\* The channel never holds more than Cap messages.
WithinCap == Len(chan) <= Cap

\* The receiver's record never goes down: the channel kept order, and a
\* duplicate arrived next to its original.
GotInOrder == \A i \in 1..(Len(got) - 1) : got[i] <= got[i + 1]

\* Witness: the newest message sent is gone from the back of the channel
\* while an older one is still in flight.
LostBehind == chan # << >> /\ chan[Len(chan)] < sent
=============================================================================
