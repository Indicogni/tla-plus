\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCTwoCopyKV -----------------------------
(* The same model with the crash switched off, so you can compare the two
   distinct counts, and the course's check of what each of your actions
   changes. Leave this file as it is. *)
EXTENDS TwoCopyKV

NoCrashNext ==
    \/ \E k \in Keys, v \in Vals : Write(k, v)
    \/ Copy

NoCrashSpec == Init /\ [][NoCrashNext]_vars

\* Every step your action allows does what the README's step 2 says, and
\* nothing else. MCTwoCopyKV.shape.cfg checks these on Spec, crash included.
WriteShape ==
    [][\A k \in Keys, v \in Vals :
         Write(k, v) => /\ primary' = [primary EXCEPT ![k] = v]
                        /\ backup' = backup]_vars

CopyShape == [][Copy => (backup' = primary /\ primary' = primary)]_vars

CrashShape == [][BackupCrash => (backup' = Empty /\ primary' = primary)]_vars

\* And each action can take its step whenever step 2 says it may: a write of
\* a new value to any key, a copy when the maps differ, a crash when the
\* backup holds something. A step that would change nothing may be left out.
ShapeEnabled ==
    /\ \A k \in Keys, v \in Vals :
           primary[k] # v => ENABLED (Write(k, v) /\ primary'[k] = v)
    /\ backup # primary => ENABLED (Copy /\ backup' = primary)
    /\ backup # Empty => ENABLED (BackupCrash /\ backup' = Empty)
=============================================================================
