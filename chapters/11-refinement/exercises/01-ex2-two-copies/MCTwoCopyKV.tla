\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCTwoCopyKV -----------------------------
(* The same model with the crash switched off, so you can compare the two
   distinct counts. Leave this file as it is. *)
EXTENDS TwoCopyKV

NoCrashNext ==
    \/ \E k \in Keys, v \in Vals : Write(k, v)
    \/ Copy

NoCrashSpec == Init /\ [][NoCrashNext]_vars
=============================================================================
