\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCMicrophone -----------------------------
(* The course's check of your fairness. CeilingSpec is the most you may
   assume: strong fairness on taking and handing back the microphone, and
   nothing about who wants to speak. MCMicrophone.cfg checks that every
   behavior of CeilingSpec satisfies your LiveSpec. Leave this file as it is. *)
EXTENDS Microphone

CeilingSpec ==
    /\ Spec
    /\ \A s \in Speakers : SF_vars(TakeMic(s))
    /\ \A s \in Speakers : SF_vars(HandBack(s))
=============================================================================
