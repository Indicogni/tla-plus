\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
\* Hand mutant M1: the comments are the reference's, so some no longer fit; WHAT.md says what changed.
-------------------------------- MODULE Scanner --------------------------------
(* Handheld scanners at a loading dock each report one received pallet to
   the inventory server over a radio link that loses packets and delivers
   the survivors in any order. The server buffers a report in memory, commits
   it to its ledger, and only then sends the scanner a beep. A crash empties
   the buffer and keeps the ledger. It abstracts away what is on the pallet,
   clocks and timeouts: a retry may come at any moment, and a report booked
   twice changes nothing. *)
EXTENDS Naturals

CONSTANTS
    Scanners,   \* the handhelds; the grader uses {s1, s2}, model values: two
                \* reports can overlap, which one scanner cannot show
    MaxCrashes  \* how many times the server may crash; the grader uses 1,
                \* enough for a crash to land between a report and its commit

\* A packet is a kind and the scanner it is about.
Packets == {"scan", "beep"} \X Scanners

VARIABLES
    scanner,    \* each scanner: "ready", "reporting" (waiting for its beep) or "confirmed"
    buffer,     \* the scanners whose report sits in the server's memory, not yet in the ledger
    ledger,     \* the scanners whose pallet is booked in the ledger
    air,        \* the packets in flight, a subset of Packets
    up,         \* TRUE while the server runs
    crashes     \* how many crashes have happened so far

vars == << scanner, buffer, ledger, air, up, crashes >>

\* >>> GAP g1 (checkpoint): TypeOK, Init, and the eight actions of the interface.
TypeOK ==
    /\ scanner \in [Scanners -> {"ready", "reporting", "confirmed"}]
    /\ buffer \subseteq Scanners
    /\ ledger \subseteq Scanners
    /\ air \subseteq Packets
    /\ up \in BOOLEAN
    /\ crashes \in 0..MaxCrashes

Init ==
    /\ scanner = [s \in Scanners |-> "ready"]
    /\ buffer = {}
    /\ ledger = {}
    /\ air = {}
    /\ up = TRUE
    /\ crashes = 0

\* A worker scans the pallet: the scanner sends the report and waits.
Report(s) ==
    /\ scanner[s] = "ready"
    /\ scanner' = [scanner EXCEPT ![s] = "reporting"]
    /\ air' = air \cup {<<"scan", s>>}
    /\ UNCHANGED << buffer, ledger, up, crashes >>

\* The scanner's retry timer: it cannot see the radio, so it may send again
\* at any moment while it waits.
Repeat(s) ==
    /\ scanner[s] = "reporting"
    /\ air' = air \cup {<<"scan", s>>}
    /\ UNCHANGED << scanner, buffer, ledger, up, crashes >>

\* A running server takes a report off the air into its buffer.
Accept(s) ==
    /\ up
    /\ <<"scan", s>> \in air
    /\ air' = (air \ {<<"scan", s>>}) \cup {<<"beep", s>>}
    /\ buffer' = buffer \cup {s}
    /\ UNCHANGED << scanner, ledger, up, crashes >>

\* The server commits a buffered report to the ledger, and only then beeps.
Commit(s) ==
    /\ up
    /\ s \in buffer
    /\ buffer' = buffer \ {s}
    /\ ledger' = ledger \cup {s}
    /\ air' = air \cup {<<"beep", s>>}
    /\ UNCHANGED << scanner, up, crashes >>

\* A beep reaches a scanner that is still waiting.
Beep(s) ==
    /\ <<"beep", s>> \in air
    /\ scanner[s] = "reporting"
    /\ scanner' = [scanner EXCEPT ![s] = "confirmed"]
    /\ air' = air \ {<<"beep", s>>}
    /\ UNCHANGED << buffer, ledger, up, crashes >>

\* The radio loses packet p.
Drop(p) ==
    /\ p \in air
    /\ air' = air \ {p}
    /\ UNCHANGED << scanner, buffer, ledger, up, crashes >>

\* The server crashes: the buffer is gone, the ledger survives.
Crash ==
    /\ up
    /\ crashes < MaxCrashes
    /\ up' = FALSE
    /\ buffer' = {}
    /\ crashes' = crashes + 1
    /\ UNCHANGED << scanner, ledger, air >>

\* A supervisor restarts the server, with an empty buffer.
Restart ==
    /\ ~up
    /\ up' = TRUE
    /\ UNCHANGED << scanner, buffer, ledger, air, crashes >>
\* <<< GAP g1

Next ==
    \/ \E s \in Scanners : Report(s)
    \/ \E s \in Scanners : Repeat(s)
    \/ \E s \in Scanners : Accept(s)
    \/ \E s \in Scanners : Commit(s)
    \/ \E s \in Scanners : Beep(s)
    \/ \E p \in Packets : Drop(p)
    \/ Crash
    \/ Restart

\* >>> GAP g2 (checkpoint): Spec, with the least fairness that gets every report confirmed. Nothing forces a loss or a crash.
\* The retry timer and the supervisor keep trying (WF). A packet can be
\* lost before it lands, again and again, so the two receiving steps need
\* SF: the server's receive loop and the scanner's receiver, over a radio
\* that is never cut off for good. Once the crashes are spent, a buffered
\* report stays buffered until it is committed, so WF is enough for Commit
\* (the server's commit loop). Nothing forces a scan, a loss or a crash.
\* The argument in full, with what breaks each assumption: ../FAIRNESS.md.
Spec ==
    /\ Init
    /\ [][Next]_vars
    /\ \A s \in Scanners :
        /\ WF_vars(Repeat(s))
        /\ SF_vars(Accept(s))
        /\ WF_vars(Commit(s))
        /\ SF_vars(Beep(s))
    /\ WF_vars(Restart)
\* <<< GAP g2

\* The witness your cfg must reach: every scanner has had its beep.
AllConfirmed == \A s \in Scanners : scanner[s] = "confirmed"
=============================================================================
