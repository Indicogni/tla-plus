\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE HitCounterUnlabelled -------------------------
(* HitCounter with one change: the Read label in front of the while loop is
   gone. The PlusCal translator refuses it. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Servers,   \* the servers; the cfgs use {s1, s2}: two is the smallest
               \* number that can interleave
    Requests   \* requests each server handles; the cfgs use 1 or 2, enough
               \* for a loop to go round more than once

(* --algorithm HitCounterUnlabelled
variables hits = 0;

process server \in Servers
variables seen = 0, served = 0;
begin
         while served < Requests do
           seen := hits;
  Write:   hits := seen + 1;
           served := served + 1;
         end while;
end process;
end algorithm; *)
\* BEGIN TRANSLATION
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
