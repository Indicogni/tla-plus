\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE Buffer --------------------------------
(* A bounded buffer between a producer and a consumer. Put adds an item
   while there is room; Take removes the oldest. It abstracts away what the
   items are and who is waiting. *)
EXTENDS Naturals, Sequences

CONSTANT Capacity       \* slots in the buffer; the cfgs use 2

VARIABLES
    buf,                \* the items in the buffer, oldest first
    next                \* the next item the producer makes

vars == << buf, next >>

Put ==
    /\ Len(buf) < Capacity
    /\ buf' = Append(buf, next)
    /\ next' = next + 1

Take ==
    /\ buf # << >>
    /\ buf' = Tail(buf)
    /\ UNCHANGED next

Init ==
    /\ buf = << >>
    /\ next = 1

Next ==
    \/ Put
    \/ Take

Spec == Init /\ [][Next]_vars
=============================================================================
