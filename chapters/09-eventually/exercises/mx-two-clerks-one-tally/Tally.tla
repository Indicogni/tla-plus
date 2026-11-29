\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE Tally -------------------------------
(* Two clerks each add one sale to a shared tally. Adding takes two steps:
   read the tally into a scratch note, then write the note plus one back.
   When both clerks are done, the shift is over. It abstracts away the
   amounts, the till and time. *)
EXTENDS Naturals

Clerks == {"c1", "c2"}

VARIABLES
    tally,  \* the shared count of sales
    note,   \* note[c] is what clerk c read
    pc,     \* pc[c] is "read", "write" or "done"
    lock    \* "free", or the clerk who holds the tally book

vars == << tally, note, pc, lock >>

TypeOK ==
    /\ tally \in 0..2
    /\ note \in [Clerks -> 0..2]
    /\ pc \in [Clerks -> {"read", "write", "done"}]
    /\ lock \in Clerks \cup {"free"}

Init ==
    /\ tally = 0
    /\ note = [c \in Clerks |-> 0]
    /\ pc = [c \in Clerks |-> "read"]
    /\ lock = "free"

Read(c) ==
    /\ pc[c] = "read"
\* >>> GAP g1 (mixed): reading the tally.
    /\ UNCHANGED lock                       \* GAP
\* <<< GAP g1
    /\ note' = [note EXCEPT ![c] = tally]
    /\ pc' = [pc EXCEPT ![c] = "write"]
    /\ UNCHANGED tally

Write(c) ==
    /\ pc[c] = "write"
    /\ tally' = note[c] + 1
    /\ pc' = [pc EXCEPT ![c] = "done"]
\* >>> GAP g2 (mixed): writing the tally back.
    /\ UNCHANGED lock                       \* GAP
\* <<< GAP g2
    /\ UNCHANGED note

\* The shift is over: both clerks are done, and nothing more happens.
ShiftOver ==
    /\ \A c \in Clerks : pc[c] = "done"
    /\ UNCHANGED vars

Next ==
    \/ \E c \in Clerks : Read(c)
    \/ \E c \in Clerks : Write(c)
    \/ ShiftOver

Spec == Init /\ [][Next]_vars /\ WF_vars(Next)

\* The requirement: by the end of the shift, the tally shows both sales.
EventuallyTwo == <>(tally = 2)

\* Witness: one clerk is done while the other has not started.
OneDoneOneWaiting == \E c, d \in Clerks : pc[c] = "done" /\ pc[d] = "read"
=============================================================================
