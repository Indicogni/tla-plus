\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE LabSamples ------------------------------
(* A clinic and a testing lab, joined by a network that can lose, repeat
   and reorder messages. The clinic asks for each sample to be tested,
   technicians use one test kit per sample and finish the test, and the
   clinic records a sample as reported when it hears the result. It
   abstracts away what the tests are, patients, couriers and time. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Samples,  \* the samples; the grader uses {s1, s2}, so two samples can
              \* be in the lab at once
    Techs,    \* the technicians; the grader uses {t1, t2}, so two of them
              \* can reach for the same sample
    Nobody    \* a model value: nobody has claimed the sample, or the
              \* technician's bench is empty

\* The messages the network can carry. The network is a set: a message, once
\* sent, stays there and can be received again, in any order, or never.
Messages ==
    [type : {"test"}, sample : Samples]
        \cup [type : {"result"}, sample : Samples, by : Techs]

VARIABLES
    wire,     \* the set of messages ever sent
    chart,    \* the clinic's view of each sample: "new", "pending" or "reported"
    tech,     \* the lab's record of who claimed each sample, or Nobody
    bench,    \* the sample on each technician's bench, or Nobody
    kits      \* test kits left in the cupboard; it starts with one per sample

vars == << wire, chart, tech, bench, kits >>

TypeOK ==
    /\ wire \subseteq Messages
    /\ chart \in [Samples -> {"new", "pending", "reported"}]
    /\ tech \in [Samples -> Techs \cup {Nobody}]
    /\ bench \in [Techs -> Samples \cup {Nobody}]
    /\ kits \in 0..Cardinality(Samples)

\* >>> GAP g1 (checkpoint): the network is empty, every sample is new, nobody has claimed anything, every bench is empty, and the cupboard holds one kit per sample.
Init ==
    /\ wire = {}
    /\ chart = [s \in Samples |-> "new"]
    /\ tech = [s \in Samples |-> Nobody]
    /\ bench = [t \in Techs |-> Nobody]
    /\ kits = Cardinality(Samples)
\* <<< GAP g1

\* >>> GAP g2 (checkpoint): the clinic sends a test request for a new sample and starts waiting for its result.
Request(s) ==
    /\ chart[s] = "new"
    /\ wire' = wire \cup {[type |-> "test", sample |-> s]}
    /\ chart' = [chart EXCEPT ![s] = "pending"]
    /\ UNCHANGED << tech, bench, kits >>
\* <<< GAP g2

\* >>> GAP g3 (checkpoint): a technician with an empty bench receives a test request and takes a kit for that sample from the cupboard, unless someone has already claimed that sample.
Claim(t, s) ==
    /\ bench[t] = Nobody
    /\ [type |-> "test", sample |-> s] \in wire
    /\ tech[s] = Nobody
    /\ tech' = [tech EXCEPT ![s] = t]
    /\ bench' = [bench EXCEPT ![t] = s]
    /\ kits' = kits - 1
    /\ UNCHANGED << wire, chart >>
\* <<< GAP g3

\* >>> GAP g4 (checkpoint): the technician finishes the test on the bench and sends the result.
Finish(t) ==
    /\ bench[t] # Nobody
    /\ wire' = wire \cup {[type |-> "result", sample |-> bench[t], by |-> t]}
    /\ bench' = [bench EXCEPT ![t] = Nobody]
    /\ tech' = [tech EXCEPT ![bench[t]] = Nobody]
    /\ UNCHANGED << chart, kits >>
\* <<< GAP g4

\* >>> GAP g5 (checkpoint): the clinic receives a result for a sample it is waiting for and records the sample as reported.
Record(s) ==
    /\ chart[s] = "pending"
    /\ \E m \in wire : m.type = "result" /\ m.sample = s
    /\ chart' = [chart EXCEPT ![s] = "reported"]
    /\ UNCHANGED << wire, tech, bench, kits >>
\* <<< GAP g5

\* >>> GAP g6 (checkpoint): the next-state relation, and the spec in the shape of every spec.
Next ==
    \/ \E s \in Samples : Request(s)
    \/ \E t \in Techs, s \in Samples : Claim(t, s)
    \/ \E t \in Techs : Finish(t)
    \/ \E s \in Samples : Record(s)

Spec == Init /\ [][Next]_vars
\* <<< GAP g6

\* The witness your cfg must reach: one sample is reported while a
\* technician still has the other on the bench.
ReportedWhileBusy ==
    /\ \E s \in Samples : chart[s] = "reported"
    /\ \E t \in Techs : bench[t] # Nobody
=============================================================================
