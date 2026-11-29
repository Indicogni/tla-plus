\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for the CP2 twin (testing lab). The engine copies this file
   to GateHidden.tla and checks it against the learner's spec. The day
   legitimately ends when every sample is reported, so the cfg turns TLC's
   deadlock check off; StuckOnlyWhenDone puts back the part of it that
   matters: the system may stop only once every sample is reported. *)
EXTENDS LabSamples

\* @lesson 05-02
KitsAccounted ==
    kits + Cardinality({s \in Samples : tech[s] # Nobody}) = Cardinality(Samples)

\* @lesson 06-02
NothingDropped ==
    \A s \in Samples : tech[s] # Nobody =>
        \/ bench[tech[s]] = s
        \/ [type |-> "result", sample |-> s, by |-> tech[s]] \in wire

\* @lesson 08-01
ReportedHadResult ==
    \A s \in Samples : chart[s] = "reported" =>
        \E t \in Techs : [type |-> "result", sample |-> s, by |-> t] \in wire

\* A step that changes nothing is no way out of a dead end, so only steps
\* that change some variable count.
\* @lesson 06-05
StuckOnlyWhenDone ==
    ~(ENABLED <<Next>>_vars) => \A s \in Samples : chart[s] = "reported"

\* A message, once sent, stays on the network.
\* @lesson 08-01
NetNeverShrinks == [][wire \subseteq wire']_wire

\* Once a sample has a technician, a repeated request never gives it another.
\* @lesson 08-05
ClaimedOnce ==
    [][\A s \in Samples : tech[s] # Nobody => tech'[s] = tech[s]]_tech

\* Once the clinic has recorded a sample as reported, it stays reported.
\* @lesson 02-04
ReportedStays ==
    [][\A s \in Samples : chart[s] = "reported" => chart'[s] = "reported"]_chart

\* @lesson 03-03
AllReported == \A s \in Samples : chart[s] = "reported"

\* @lesson 06-02
BothBusy == \A t \in Techs : bench[t] # Nobody

\* One technician has claimed every sample, so a bench was emptied and used
\* again.
\* @lesson 02-02
SameTechTwice == \E t \in Techs : \A s \in Samples : tech[s] = t

\* @lesson 08-02
RepeatAfterReported ==
    \E s \in Samples :
        /\ chart[s] = "reported"
        /\ [type |-> "test", sample |-> s] \in wire
        /\ \E t \in Techs : bench[t] = Nobody
        /\ \E r \in Samples : r # s /\ [type |-> "test", sample |-> r] \in wire /\ tech[r] = Nobody
=============================================================================
