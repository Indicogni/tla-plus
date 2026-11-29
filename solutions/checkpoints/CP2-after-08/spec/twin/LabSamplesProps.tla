\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE LabSamplesProps ---------------------------
(* Your property for the testing lab. The grader checks Safety on the
   reference spec and on every mutant. LabSamplesProps.cfg checks it on your
   own spec, with three samples. *)
EXTENDS LabSamples

\* >>> GAP g1 (checkpoint): every claimed sample took exactly one kit from the cupboard and no kit left for any other reason, a claimed sample is never dropped, and nothing is reported before its test is finished. State it in terms of the variables.
Safety ==
    /\ kits + Cardinality({s \in Samples : tech[s] # Nobody}) = Cardinality(Samples)
    /\ \A s \in Samples : tech[s] # Nobody =>
           \/ bench[tech[s]] = s
           \/ [type |-> "result", sample |-> s, by |-> tech[s]] \in wire
    /\ \A s \in Samples : chart[s] = "reported" =>
           \E t \in Techs : [type |-> "result", sample |-> s, by |-> t] \in wire
\* <<< GAP g1
=============================================================================
