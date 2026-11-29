\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE ApplyClockKV -----------------------------
(* The question at the end of 11-04-ex1, committed so that its answer rests
   on a run: the clock swings on every PrimaryApply, including an apply that
   writes the value a key already holds. ClockedKV's Write must change the
   key's value, so that apply swings the beat and leaves the shadow store
   alone, and no ClockedKV step explains it. *)
EXTENDS ReplicatedKV

VARIABLE clock  \* "tick" or "tock"

Swing(b) == IF b = "tick" THEN "tock" ELSE "tick"

ApplyClockInit ==
    /\ Init
    /\ clock = "tick"

\* The clock swings on every apply, whether or not the primary's map changes,
\* and on no other step.
ApplyClockNext ==
    \/ /\ PrimaryApply
       /\ clock' = Swing(clock)
    \/ /\ \/ \E k \in Keys, v \in Vals : ClientPut(k, v)
          \/ BackupApply
          \/ ClientAck
          \/ BackupCrash
       /\ UNCHANGED clock

ApplyClockSpec == ApplyClockInit /\ [][ApplyClockNext]_<< vars, clock >>

CK == INSTANCE ClockedKV WITH store <- primary, beat <- clock

CKInit == CK!Init
CKStep == [][CK!Next]_CK!vars

ShadowFull == CK!AllWritten
=============================================================================
