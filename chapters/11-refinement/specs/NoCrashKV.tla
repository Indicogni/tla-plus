\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE NoCrashKV -------------------------------
(* ReplicatedKV with the backup crash removed, for lesson 11-01's distinct
   counts: the same protocol, the same constants, one action fewer. *)
EXTENDS ReplicatedKV

NoCrashNext ==
    \/ \E k \in Keys, v \in Vals : ClientPut(k, v)
    \/ PrimaryApply
    \/ BackupApply
    \/ ClientAck

NoCrashSpec == Init /\ [][NoCrashNext]_vars
=============================================================================
