\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE CountedGarageTrace -------------------------
(* Evidence for the trace answer, not a lesson model: GarageTrace with
   one change. The controller also logs the count it comes back with after
   a recovery, and the TraceSpec checks it, as it checks every other count.
   Everything else is GarageTrace. *)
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

\* The recovery now carries the count the controller came back with.
MatchRecover ==
    /\ Is("recover")
    /\ G!Recover
    /\ free = Entry.free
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
