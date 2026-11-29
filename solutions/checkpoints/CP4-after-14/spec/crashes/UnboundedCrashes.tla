\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE UnboundedCrashes ---------------------------
(* Evidence for FAIRNESS.md, not part of the drill: the reference autosave
   service with no crash budget, so the server may crash as often as it
   likes, and with strong fairness on every step that stands for a machine. *)
EXTENDS Naturals

CONSTANT Clients    \* the editors; the cfg uses {c1, c2}, model values

Msgs == {"save", "ok"} \X Clients

VARIABLES
    client,     \* each client: "editing", "saving" (waiting to hear) or "saved"
    mem,        \* the clients whose save sits in the server's memory, not yet on disk
    disk,       \* the clients whose save is on disk
    net,        \* the messages in flight, a subset of Msgs
    up          \* TRUE while the server runs

vars == << client, mem, disk, net, up >>

TypeOK ==
    /\ client \in [Clients -> {"editing", "saving", "saved"}]
    /\ mem \subseteq Clients
    /\ disk \subseteq Clients
    /\ net \subseteq Msgs
    /\ up \in BOOLEAN

Init ==
    /\ client = [c \in Clients |-> "editing"]
    /\ mem = {}
    /\ disk = {}
    /\ net = {}
    /\ up = TRUE

Save(c) ==
    /\ client[c] = "editing"
    /\ client' = [client EXCEPT ![c] = "saving"]
    /\ net' = net \cup {<<"save", c>>}
    /\ UNCHANGED << mem, disk, up >>

Resend(c) ==
    /\ client[c] = "saving"
    /\ net' = net \cup {<<"save", c>>}
    /\ UNCHANGED << client, mem, disk, up >>

Receive(c) ==
    /\ up
    /\ <<"save", c>> \in net
    /\ net' = net \ {<<"save", c>>}
    /\ mem' = mem \cup {c}
    /\ UNCHANGED << client, disk, up >>

Flush(c) ==
    /\ up
    /\ c \in mem
    /\ mem' = mem \ {c}
    /\ disk' = disk \cup {c}
    /\ net' = net \cup {<<"ok", c>>}
    /\ UNCHANGED << client, up >>

Hear(c) ==
    /\ <<"ok", c>> \in net
    /\ client[c] = "saving"
    /\ client' = [client EXCEPT ![c] = "saved"]
    /\ net' = net \ {<<"ok", c>>}
    /\ UNCHANGED << mem, disk, up >>

Lose(m) ==
    /\ m \in net
    /\ net' = net \ {m}
    /\ UNCHANGED << client, mem, disk, up >>

\* The server crashes, with no budget: memory is gone, the disk survives.
Crash ==
    /\ up
    /\ up' = FALSE
    /\ mem' = {}
    /\ UNCHANGED << client, disk, net >>

Restart ==
    /\ ~up
    /\ up' = TRUE
    /\ UNCHANGED << client, mem, disk, net >>

Next ==
    \/ \E c \in Clients : Save(c)
    \/ \E c \in Clients : Resend(c)
    \/ \E c \in Clients : Receive(c)
    \/ \E c \in Clients : Flush(c)
    \/ \E c \in Clients : Hear(c)
    \/ \E m \in Msgs : Lose(m)
    \/ Crash
    \/ Restart

\* More fairness than the reference: strong fairness on all five machines.
Spec ==
    /\ Init
    /\ [][Next]_vars
    /\ \A c \in Clients :
        /\ SF_vars(Resend(c))
        /\ SF_vars(Receive(c))
        /\ SF_vars(Flush(c))
        /\ SF_vars(Hear(c))
    /\ SF_vars(Restart)

\* The reference Liveness: every editor who presses save hears "saved".
Liveness == \A c \in Clients : (client[c] = "saving") ~> (client[c] = "saved")

=============================================================================
