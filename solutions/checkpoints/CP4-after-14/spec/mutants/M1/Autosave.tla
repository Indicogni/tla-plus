\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
\* Hand mutant M1: the comments are the reference's, so some no longer fit; WHAT.md says what changed.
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
TypeOK ==
    /\ client \in [Clients -> {"editing", "saving", "saved"}]
    /\ mem \subseteq Clients
    /\ disk \subseteq Clients
    /\ net \subseteq Msgs
    /\ up \in BOOLEAN
    /\ crashes \in 0..MaxCrashes

Init ==
    /\ client = [c \in Clients |-> "editing"]
    /\ mem = {}
    /\ disk = {}
    /\ net = {}
    /\ up = TRUE
    /\ crashes = 0

\* The editor presses save: the client sends the document and waits.
Save(c) ==
    /\ client[c] = "editing"
    /\ client' = [client EXCEPT ![c] = "saving"]
    /\ net' = net \cup {<<"save", c>>}
    /\ UNCHANGED << mem, disk, up, crashes >>

\* The client's retry timer: it cannot see the network, so it may send
\* again at any moment while it waits.
Resend(c) ==
    /\ client[c] = "saving"
    /\ net' = net \cup {<<"save", c>>}
    /\ UNCHANGED << client, mem, disk, up, crashes >>

\* A running server takes a save off the network into memory.
Receive(c) ==
    /\ up
    /\ <<"save", c>> \in net
    /\ net' = (net \ {<<"save", c>>}) \cup {<<"ok", c>>}
    /\ mem' = mem \cup {c}
    /\ UNCHANGED << client, disk, up, crashes >>

\* The server writes a buffered save to disk, and only then confirms it.
Flush(c) ==
    /\ up
    /\ c \in mem
    /\ mem' = mem \ {c}
    /\ disk' = disk \cup {c}
    /\ net' = net \cup {<<"ok", c>>}
    /\ UNCHANGED << client, up, crashes >>

\* A confirmation reaches a client that is still waiting.
Hear(c) ==
    /\ <<"ok", c>> \in net
    /\ client[c] = "saving"
    /\ client' = [client EXCEPT ![c] = "saved"]
    /\ net' = net \ {<<"ok", c>>}
    /\ UNCHANGED << mem, disk, up, crashes >>

\* The network loses message m.
Lose(m) ==
    /\ m \in net
    /\ net' = net \ {m}
    /\ UNCHANGED << client, mem, disk, up, crashes >>

\* The server crashes: memory is gone, the disk survives.
Crash ==
    /\ up
    /\ crashes < MaxCrashes
    /\ up' = FALSE
    /\ mem' = {}
    /\ crashes' = crashes + 1
    /\ UNCHANGED << client, disk, net >>

\* A supervisor restarts the server, with an empty memory.
Restart ==
    /\ ~up
    /\ up' = TRUE
    /\ UNCHANGED << client, mem, disk, net, crashes >>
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
\* The retry timer and the supervisor keep trying (WF). A delivery can be
\* lost before it lands, again and again, so the two receiving steps need
\* SF: the server's receive loop and the client's listener, over a network
\* that is never cut off for good. Once the crashes are spent, a buffered
\* save stays buffered until it is flushed, so WF is enough for Flush (the
\* server's write loop). Nothing forces a save, a loss or a crash. The
\* argument in full, with what breaks each assumption: FAIRNESS.md.
Spec ==
    /\ Init
    /\ [][Next]_vars
    /\ \A c \in Clients :
        /\ WF_vars(Resend(c))
        /\ SF_vars(Receive(c))
        /\ WF_vars(Flush(c))
        /\ SF_vars(Hear(c))
    /\ WF_vars(Restart)
\* <<< GAP g2

\* The witness your cfg must reach: every editor has heard "saved".
AllSaved == \A c \in Clients : client[c] = "saved"
=============================================================================
