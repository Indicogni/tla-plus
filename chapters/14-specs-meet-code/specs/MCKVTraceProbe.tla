\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCKVTraceProbe ----------------------------
(* A probe for reading a rejected log: KVTrace plus one invariant that fails
   in the state where the spec is stuck before the end of the log. Its trace
   is the longest prefix of the log the spec can follow, ending in the state
   just before the first entry it cannot match. This is exact because every
   KVTrace step is forced by its log entry: from each state at most one
   action is enabled, so there is one path and one dead end. *)
EXTENDS KVTrace

StillFollowing == l < Len(Trace) => ENABLED Next
=============================================================================
