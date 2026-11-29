\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCSolderingIron ----------------------------
(* The course's check that your fairness does not assume too much. CeilingSpec
   is the most the repair cafe gives you: strong fairness on the four routine
   steps, and nothing at all about needing the iron or managing without it.
   MCSolderingIron.cfg checks that every behavior of CeilingSpec satisfies
   your Spec. If one does not, your Spec rules out a session the cafe allows,
   such as one in which nobody needs to solder. Leave this file as it is. *)
EXTENDS SolderingIron

CeilingSpec ==
    /\ Init
    /\ [][Next]_vars
    /\ \A b \in Benches : SF_vars(PassOn(b))
    /\ \A b \in Benches : SF_vars(Receive(b))
    /\ \A b \in Benches : SF_vars(Solder(b))
    /\ \A b \in Benches : SF_vars(Finish(b))
=============================================================================
