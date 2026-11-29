\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCTwoCopyIntent ----------------------------
(* ReplicatedKV, the design that passes lesson 11-02's check against AtomicKV,
   checked against the over-specified TwoCopyIntent instead. store is read
   off the primary, as before; backup has the same name in both modules and
   is substituted by name. *)
EXTENDS ReplicatedKV

TC == INSTANCE TwoCopyIntent WITH store <- primary

TCInit == TC!Init
TCStep == [][TC!Next]_TC!vars
=============================================================================
