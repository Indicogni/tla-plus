\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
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
TypeOK == TRUE                               \* GAP
Init == FALSE                                \* GAP
Report(s) == FALSE                           \* GAP
Repeat(s) == FALSE                           \* GAP
Accept(s) == FALSE                           \* GAP
Commit(s) == FALSE                           \* GAP
Beep(s) == FALSE                             \* GAP
Drop(p) == FALSE                             \* GAP
Crash == FALSE                               \* GAP
Restart == FALSE                             \* GAP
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
Spec == Init /\ [][Next]_vars                \* GAP
\* <<< GAP g2

\* The witness your cfg must reach: every scanner has had its beep.
AllConfirmed == \A s \in Scanners : scanner[s] = "confirmed"
=============================================================================
