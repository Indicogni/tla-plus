\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for the CP4 twin (the dock scanners). The engine copies this
   file to GateHidden.tla and checks it against the learner's spec. It
   EXTENDS the learner's ScannerProps, not Scanner, so that it can check the
   learner's mapping Ref. Every name starts with Hidden, so that it cannot
   clash with a helper the learner defines. *)
EXTENDS ScannerProps

\* @lesson 05-05
HiddenTypes ==
    /\ scanner \in [Scanners -> {"ready", "reporting", "confirmed"}]
    /\ buffer \subseteq Scanners
    /\ ledger \subseteq Scanners
    /\ air \subseteq Packets
    /\ up \in BOOLEAN
    /\ crashes \in 0..MaxCrashes

\* A scanner turns green only for a pallet that is in the ledger.
\* @lesson 14-05
HiddenGreenMeansBooked == \A s \in Scanners : scanner[s] = "confirmed" => s \in ledger

\* The server beeps only for what it has committed: a crash cannot take back
\* a beep that is already in flight.
\* @lesson 13-01
HiddenBeepMeansBooked == \A s \in Scanners : <<"beep", s>> \in air => s \in ledger

\* Nothing reaches the server that a scanner did not send.
\* @lesson 08-02
HiddenNothingUnsent == \A s \in Scanners : s \in buffer \cup ledger => scanner[s] # "ready"

\* A server that is down holds nothing in its buffer: a crash empties it,
\* and a server that is down takes nothing in.
\* @lesson 13-01
HiddenCrashForgets == ~up => buffer = {}

\* A report reaches the ledger only from the buffer, and leaves the buffer as
\* it does.
\* @lesson 13-01
HiddenCommitFromBuffer ==
    [][\A s \in Scanners : s \in ledger' \ ledger => (s \in buffer /\ s \notin buffer')]_vars

\* The ledger keeps what it holds, and green stays green.
\* @lesson 04-03
HiddenNothingUndone ==
    [][/\ ledger \subseteq ledger'
       /\ \A s \in Scanners : scanner[s] = "confirmed" => scanner'[s] = "confirmed"]_vars

\* The mapping sees the work: a scan is the handbook's Scan, the first
\* commit of a waiting scanner's report is its Book, and the beep is its
\* Acknowledge. A mapping that leaves every pallet where it started passes
\* Ref!Spec and Ref!Liveness, and fails here.
\* @lesson 11-03
HiddenMappingSeesTheWork ==
    [][\A s \in Scanners :
         /\ (scanner[s] = "ready" /\ scanner'[s] = "reporting") => Ref!Scan(s)
         /\ (scanner'[s] = "reporting" /\ s \notin ledger /\ s \in ledger') => Ref!Book(s)
         /\ (scanner[s] = "reporting" /\ scanner'[s] = "confirmed") => Ref!Acknowledge(s)]_vars

\* Every scanned pallet is confirmed to its scanner. One PROPERTY, so that
\* TLC names it when it fails.
\* @lesson 10-03
HiddenEveryReportConfirmed == \A s \in Scanners : (scanner[s] = "reporting") ~> (scanner[s] = "confirmed")

\* The pallet is booked and its beep was lost: the scanner has to send
\* again, and the server has to confirm a pallet it already booked.
\* @lesson 08-02
HiddenBeepLostAfterCommit ==
    \E s \in Scanners :
        /\ s \in ledger
        /\ scanner[s] = "reporting"
        /\ s \notin buffer
        /\ <<"beep", s>> \notin air

\* Both reports sit in the buffer at once, not yet in the ledger.
\* @lesson 06-03
HiddenBothBuffered == buffer = Scanners

\* Every scanner turned green in a shift where the server crashed.
\* @lesson 13-01
HiddenConfirmedThroughCrash ==
    /\ crashes = MaxCrashes
    /\ \A s \in Scanners : scanner[s] = "confirmed"
=============================================================================
