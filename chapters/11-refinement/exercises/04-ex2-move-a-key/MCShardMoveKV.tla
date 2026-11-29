\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCShardMoveKV -----------------------------
(* The course's check of your Migrate and your mapping. Clients here write
   only to keys that shard A still owns, so the only way a value can reach
   shard B is a move that carries it. Leave this file as it is. *)
EXTENDS ShardMoveKV

WriteOnA(k, v) ==
    /\ owner[k] = "A"
    /\ Write(k, v)

\* Every key is on shard B, so nothing is left to write: the designed end of
\* this check, stated as an action instead of a deadlock.
AllMoved ==
    /\ \A k \in Keys : owner[k] = "B"
    /\ UNCHANGED vars

GraderNext ==
    \/ \E k \in Keys, v \in Vals : WriteOnA(k, v)
    \/ \E k \in Keys : Migrate(k)
    \/ AllMoved

GraderSpec == Init /\ [][GraderNext]_vars

\* Witness: shard B holds a written value, which only a move can put there.
CarriedOver == \E k \in Keys : b[k] # NoVal
=============================================================================
