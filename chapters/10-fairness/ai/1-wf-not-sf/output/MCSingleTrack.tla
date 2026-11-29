\* COURSE CHECK in an untrusted folder. The course wrote this file, not the assistant. Leave it as it is.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCSingleTrack -----------------------------
(* The course's check of a repaired Spec. CeilingSpec is the most a repair may
   assume: strong fairness on entering and leaving the section, and nothing
   about when trains arrive. MCSingleTrack.cfg checks that every behavior of
   CeilingSpec satisfies Spec, so a repair cannot pass by forcing trains to
   keep arriving, or by assuming anything stronger. *)
EXTENDS SingleTrack

CeilingSpec ==
    /\ Init
    /\ [][Next]_vars
    /\ \A t \in Trains : SF_vars(Enter(t))
    /\ \A t \in Trains : SF_vars(Leave(t))
=============================================================================
