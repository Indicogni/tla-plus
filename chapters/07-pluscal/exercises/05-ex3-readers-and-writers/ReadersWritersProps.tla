\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE ReadersWritersProps -------------------------
(* The course's check of your Exclusive. It asks your definition about five
   sample situations, by putting chosen values in place of reading and
   writing. A claim that is TRUE everywhere, or that forbids two readers,
   fails here. Leave this file as it is. *)
EXTENDS ReadersWriters

R1 == CHOOSE r \in Readers : TRUE
W1 == CHOOSE w \in Writers : TRUE
W2 == CHOOSE w \in Writers : w # W1

ReaderWithWriter == INSTANCE ReadersWriters WITH reading <- {R1}, writing <- {W1}
TwoWriters == INSTANCE ReadersWriters WITH reading <- {}, writing <- {W1, W2}
AllReaders == INSTANCE ReadersWriters WITH reading <- Readers, writing <- {}
OneWriter == INSTANCE ReadersWriters WITH reading <- {}, writing <- {W1}
Empty == INSTANCE ReadersWriters WITH reading <- {}, writing <- {}

\* Your Exclusive must reject the first two situations and allow the rest.
ExclusiveJudgesSamples ==
    /\ ~ReaderWithWriter!Exclusive
    /\ ~TwoWriters!Exclusive
    /\ AllReaders!Exclusive
    /\ OneWriter!Exclusive
    /\ Empty!Exclusive
=============================================================================
