\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE LooseGarageTrace ---------------------------
(* Evidence for the trace answer, not a lesson model: the teammate's
   proposal. A recovery may come back with any count, "because the count is
   approximate after a reboot". Everything else is GarageTrace. *)
EXTENDS Naturals, Sequences, TraceLog

CONSTANT Spaces     \* as in Garage; the cfg uses 3

VARIABLES free, up, l

vars == << free, up, l >>

G == INSTANCE Garage

Entry == Trace[l + 1]

Is(op) ==
    /\ l < Len(Trace)
    /\ Entry.op = op

TypeOK ==
    /\ G!TypeOK
    /\ l \in 0..Len(Trace)

Init ==
    /\ G!Init
    /\ l = 0

\* A logged entry is Garage's Enter, and the count the controller logged
\* must be the count the contract holds afterwards.
MatchEnter ==
    /\ Is("enter")
    /\ G!Enter
    /\ free' = Entry.free
    /\ l' = l + 1

MatchLeave ==
    /\ Is("leave")
    /\ G!Leave
    /\ free' = Entry.free
    /\ l' = l + 1

MatchCrash ==
    /\ Is("crash")
    /\ G!Crash
    /\ l' = l + 1

\* The teammate's recovery: any count at all.
MatchRecover ==
    /\ Is("recover")
    /\ ~up
    /\ up' = TRUE
    /\ free' \in 0..Spaces
    /\ l' = l + 1

Next ==
    \/ MatchEnter
    \/ MatchLeave
    \/ MatchCrash
    \/ MatchRecover

Spec == Init /\ [][Next]_vars

\* Violated exactly when every entry has been matched: the log is accepted.
TraceUnfinished == l < Len(Trace)
=============================================================================
