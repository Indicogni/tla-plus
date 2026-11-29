\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE LikeCounter ------------------------------
(* Two web servers each record one like on the same post, in a counter kept
   in a shared cache. A teammate's model, in which the read step does the
   whole increment and the write step does nothing, because "count = count
   + 1" looks like one line. Abstracted away: the post, the users, the
   network, and the cache's own failures. *)
EXTENDS Naturals, FiniteSets

CONSTANT Servers  \* the web servers; the cfgs use {s1, s2}, the fewest that
                  \* can race, each recording one like

VARIABLES
    count,  \* the like counter in the cache
    seen,   \* seen[s] is the value server s read from the cache (0 before)
    pc      \* pc[s]: "read", "write" or "done"

vars == << count, seen, pc >>

TypeOK ==
    /\ count \in 0..Cardinality(Servers)
    /\ seen \in [Servers -> 0..Cardinality(Servers)]
    /\ pc \in [Servers -> {"read", "write", "done"}]

Init ==
    /\ count = 0
    /\ seen = [s \in Servers |-> 0]
    /\ pc = [s \in Servers |-> "read"]

\* The code's first call: n = cache.get("likes")
\* >>> GAP g1 (core): read the counter into seen[s]; nothing shared changes.
Read(s) ==
    /\ pc[s] = "read"
    /\ count' = count + 1                    \* GAP
    /\ UNCHANGED seen                        \* GAP
    /\ pc' = [pc EXCEPT ![s] = "write"]
\* <<< GAP g1

\* The code's second call: cache.set("likes", n + 1)
\* >>> GAP g2 (core): write back what this server read, plus one.
Write(s) ==
    /\ pc[s] = "write"
    /\ UNCHANGED << count, seen >>           \* GAP
    /\ pc' = [pc EXCEPT ![s] = "done"]
\* <<< GAP g2

\* Both servers have finished; from here on nothing changes.
Finished ==
    /\ \A s \in Servers : pc[s] = "done"
    /\ UNCHANGED vars

Next ==
    \/ \E s \in Servers :
        \/ Read(s)
        \/ Write(s)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* The product's rule: once every server has recorded its like, the counter
\* shows every like.
NoLostLike == (\A s \in Servers : pc[s] = "done") => count = Cardinality(Servers)

\* Witness: every server has finished.
AllDone == \A s \in Servers : pc[s] = "done"
=============================================================================
