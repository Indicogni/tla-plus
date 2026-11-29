\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for checkpoint CP4 (the autosave service). The engine copies
   this file to GateHidden.tla and checks it against the learner's spec. It
   EXTENDS the learner's AutosaveProps, not Autosave, so that it can check
   the learner's mapping Ref. Every name starts with Hidden, so that it
   cannot clash with a helper the learner defines. *)
EXTENDS AutosaveProps

\* @lesson 05-05
HiddenTypes ==
    /\ client \in [Clients -> {"editing", "saving", "saved"}]
    /\ mem \subseteq Clients
    /\ disk \subseteq Clients
    /\ net \subseteq Msgs
    /\ up \in BOOLEAN
    /\ crashes \in 0..MaxCrashes

\* A client hears "saved" only for a save that is on disk.
\* @lesson 14-05
HiddenSavedMeansOnDisk == \A c \in Clients : client[c] = "saved" => c \in disk

\* The server confirms only what it has written: a crash cannot take back
\* a confirmation that is already in flight.
\* @lesson 13-01
HiddenOkMeansOnDisk == \A c \in Clients : <<"ok", c>> \in net => c \in disk

\* Nothing reaches the server that an editor did not send.
\* @lesson 08-02
HiddenNothingUnsent == \A c \in Clients : c \in mem \cup disk => client[c] # "editing"

\* A server that is down holds nothing in memory: a crash empties it, and a
\* server that is down takes nothing in.
\* @lesson 13-01
HiddenCrashForgets == ~up => mem = {}

\* A save reaches the disk only from memory, and leaves memory as it does.
\* @lesson 13-01
HiddenWriteFromMemory ==
    [][\A c \in Clients : c \in disk' \ disk => (c \in mem /\ c \notin mem')]_vars

\* The disk keeps what it holds, and "saved" stays "saved".
\* @lesson 04-03
HiddenNothingUndone ==
    [][/\ disk \subseteq disk'
       /\ \A c \in Clients : client[c] = "saved" => client'[c] = "saved"]_vars

\* The mapping sees the work: pressing save is the sheet's Send, the first
\* write to disk of a waiting editor's save is its Store, and hearing the ok
\* is its Confirm. A mapping that leaves every document where it started
\* passes Ref!Spec and Ref!Liveness, and fails here.
\* @lesson 11-03
HiddenMappingSeesTheWork ==
    [][\A c \in Clients :
         /\ (client[c] = "editing" /\ client'[c] = "saving") => Ref!Send(c)
         /\ (client'[c] = "saving" /\ c \notin disk /\ c \in disk') => Ref!Store(c)
         /\ (client[c] = "saving" /\ client'[c] = "saved") => Ref!Confirm(c)]_vars

\* Every editor who presses save hears "saved". One PROPERTY, so that TLC
\* names it when it fails.
\* @lesson 10-03
HiddenEverySaveConfirmed == \A c \in Clients : (client[c] = "saving") ~> (client[c] = "saved")

\* The save is on disk and its "ok" was lost: the client has to send again,
\* and the server has to confirm a save it already holds.
\* @lesson 08-02
HiddenOkLostAfterFlush ==
    \E c \in Clients :
        /\ c \in disk
        /\ client[c] = "saving"
        /\ c \notin mem
        /\ <<"ok", c>> \notin net

\* Both saves sit in memory at once, not yet on disk.
\* @lesson 06-03
HiddenBothBuffered == mem = Clients

\* Every editor heard "saved" in a run where the server crashed.
\* @lesson 13-01
HiddenSavedThroughCrash ==
    /\ crashes = MaxCrashes
    /\ \A c \in Clients : client[c] = "saved"
=============================================================================
