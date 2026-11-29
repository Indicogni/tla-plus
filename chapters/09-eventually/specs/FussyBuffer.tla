\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE FussyBuffer -----------------------------
(* BoundedBuffer with a fussy consumer: an item that fails inspection goes
   back into the buffer. It differs from specs/BoundedBuffer.tla in one
   marked place: the action Return, and its disjunct in Next. *)
EXTENDS Naturals

CONSTANTS
    Items,  \* items in the batch; the cfg uses 3, one more than Cap, so the
            \* producer must wait for the consumer at least once
    Cap     \* places in the buffer; the cfg uses 2

VARIABLES
    buf,    \* items in the buffer now
    made,   \* items the producer has put in so far
    taken   \* items the consumer has taken out so far

vars == << buf, made, taken >>

TypeOK ==
    /\ buf \in 0..Cap
    /\ made \in 0..Items
    /\ taken \in 0..Items

Init ==
    /\ buf = 0
    /\ made = 0
    /\ taken = 0

Put ==
    /\ made < Items
    /\ buf < Cap
    /\ buf' = buf + 1
    /\ made' = made + 1
    /\ UNCHANGED taken

Take ==
    /\ buf > 0
    /\ buf' = buf - 1
    /\ taken' = taken + 1
    /\ UNCHANGED made

\* The one change: an item fails inspection and goes back into the buffer.
\* Nothing guards it with ~Done, so an item can come back after the whole
\* batch has been taken, and reopen it.
Return ==
    /\ taken > 0
    /\ buf < Cap
    /\ buf' = buf + 1
    /\ taken' = taken - 1
    /\ UNCHANGED made

\* The whole batch has gone through.
Done == taken = Items

\* Once the batch is through, the system may rest. This disjunct changes
\* nothing; lesson 09-05 explains why it is here.
Finished ==
    /\ Done
    /\ UNCHANGED vars

Next ==
    \/ Put
    \/ Take
    \/ Return
    \/ Finished

\* The shape from chapter 04, and nothing more.
Spec == Init /\ [][Next]_vars

\* The same, plus the assumption that the system does not stop while a real
\* step is possible. Chapter 10 derives exactly what WF says.
FairSpec == Spec /\ WF_vars(Next)

\* Safety: no item appears or vanishes.
Conservation == made = taken + buf

\* Liveness: the batch gets through.
EventuallyDone == <>Done

\* Witness: the buffer is full, so the producer has had to wait.
BufferFull == buf = Cap
=============================================================================
