\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE HitCounter -----------------------------
(* Web servers count page hits in one shared counter. Each server handles
   its requests in a loop; for every request it reads the counter in one
   database call and writes the new value in a second call. It abstracts
   away the database, the network, and what a request is. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Servers,   \* the servers; the cfgs use {s1, s2}: two is the smallest
               \* number that can interleave
    Requests   \* requests each server handles; the cfgs use 1 or 2, enough
               \* for a loop to go round more than once

(* --algorithm HitCounter
variables hits = 0;

process server \in Servers
variables seen = 0, served = 0;
begin
  Read:  while served < Requests do
           seen := hits;
  Write:   hits := seen + 1;
           served := served + 1;
         end while;
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, hits, seen, served

vars == << pc, hits, seen, served >>

ProcSet == (Servers)

Init == (* Global variables *)
        /\ hits = 0
        (* Process server *)
        /\ seen = [self \in Servers |-> 0]
        /\ served = [self \in Servers |-> 0]
        /\ pc = [self \in ProcSet |-> "Read"]

Read(self) == /\ pc[self] = "Read"
              /\ IF served[self] < Requests
                    THEN /\ seen' = [seen EXCEPT ![self] = hits]
                         /\ pc' = [pc EXCEPT ![self] = "Write"]
                    ELSE /\ pc' = [pc EXCEPT ![self] = "Done"]
                         /\ seen' = seen
              /\ UNCHANGED << hits, served >>

Write(self) == /\ pc[self] = "Write"
               /\ hits' = seen[self] + 1
               /\ served' = [served EXCEPT ![self] = served[self] + 1]
               /\ pc' = [pc EXCEPT ![self] = "Read"]
               /\ seen' = seen

server(self) == Read(self) \/ Write(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in Servers: server(self))
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

TypeOK ==
    /\ pc \in [Servers -> {"Read", "Write", "Done"}]
    /\ hits \in Nat
    /\ seen \in [Servers -> Nat]
    /\ served \in [Servers -> 0..Requests]

\* Once every server has finished, every request was counted.
AllCounted ==
    (\A s \in Servers : pc[s] = "Done") => hits = Requests * Cardinality(Servers)

\* Witnesses. Every server finished with every hit counted, or with one lost.
EveryHitCounted ==
    /\ \A s \in Servers : pc[s] = "Done"
    /\ hits = Requests * Cardinality(Servers)
HitLost ==
    /\ \A s \in Servers : pc[s] = "Done"
    /\ hits < Requests * Cardinality(Servers)

\* Broken on purpose (03-03): claim that no run ever finishes, so that TLC
\* prints a complete run as the counterexample.
NeverFinished == ~(\A s \in Servers : pc[s] = "Done")
=============================================================================
