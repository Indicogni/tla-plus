\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE Autosave --------------------------------
(* Editors save one document each to a server over a network that loses
   messages and delivers the survivors in any order. The server buffers a
   save in memory, writes it to disk, and only then confirms it. A crash
   empties the memory and keeps the disk. It abstracts away the document's
   contents, versions, clocks and timeouts: a retry may come at any moment,
   and saving the same document twice writes the same thing twice. *)
EXTENDS Naturals

CONSTANTS
    Clients,    \* the editors; the grader uses {c1, c2}, model values: two
                \* saves can overlap, which one client cannot show
    MaxCrashes  \* how many times the server may crash; the grader uses 1,
                \* enough for a crash to land between a save and its flush

\* A message is a kind and the client it is about.
Msgs == {"save", "ok"} \X Clients

VARIABLES
    client,     \* each client: "editing", "saving" (waiting to hear) or "saved"
    mem,        \* the clients whose save sits in the server's memory, not yet on disk
    disk,       \* the clients whose save is on disk
    net,        \* the messages in flight, a subset of Msgs
    up,         \* TRUE while the server runs
    crashes     \* how many crashes have happened so far

vars == << client, mem, disk, net, up, crashes >>

\* >>> GAP g1 (checkpoint): TypeOK, Init, and the eight actions of the interface.
TypeOK == TRUE                               \* GAP
Init == FALSE                                \* GAP
Save(c) == FALSE                             \* GAP
Resend(c) == FALSE                           \* GAP
Receive(c) == FALSE                          \* GAP
Flush(c) == FALSE                            \* GAP
Hear(c) == FALSE                             \* GAP
Lose(m) == FALSE                             \* GAP
Crash == FALSE                               \* GAP
Restart == FALSE                             \* GAP
\* <<< GAP g1

Next ==
    \/ \E c \in Clients : Save(c)
    \/ \E c \in Clients : Resend(c)
    \/ \E c \in Clients : Receive(c)
    \/ \E c \in Clients : Flush(c)
    \/ \E c \in Clients : Hear(c)
    \/ \E m \in Msgs : Lose(m)
    \/ Crash
    \/ Restart

\* >>> GAP g2 (checkpoint): Spec, with the least fairness that gets every save confirmed. Nothing forces a loss or a crash.
Spec == Init /\ [][Next]_vars                \* GAP
\* <<< GAP g2

\* The witness your cfg must reach: every editor has heard "saved".
AllSaved == \A c \in Clients : client[c] = "saved"
=============================================================================
