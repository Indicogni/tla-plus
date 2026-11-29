\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE LikeCounter -----------------------------
(* App servers record "likes" on one post, in a shared counter in a
   database. The model says a like is one step. The real code makes two
   database calls: one reads the counter, the next writes the new value.
   It abstracts away the database, users, and unliking. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Servers,  \* the app servers, one like each; the cfg uses {s1, s2}, the
              \* solo cfg {s1}: one server alone cannot race
    Start     \* likes the post already had; the cfg uses 0, the solo cfg 2

(* --algorithm LikeCounter
variables likes = Start;

process server \in Servers
variables seen = 0;
begin
\* >>> GAP g1 (core): model the real code: one label per database call, named Read and Write.
  Read:  seen := likes;
  Write: likes := seen + 1;
\* <<< GAP g1
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, likes, seen

vars == << pc, likes, seen >>

ProcSet == (Servers)

Init == (* Global variables *)
        /\ likes = Start
        (* Process server *)
        /\ seen = [self \in Servers |-> 0]
        /\ pc = [self \in ProcSet |-> "Read"]

Read(self) == /\ pc[self] = "Read"
              /\ seen' = [seen EXCEPT ![self] = likes]
              /\ pc' = [pc EXCEPT ![self] = "Write"]
              /\ likes' = likes

Write(self) == /\ pc[self] = "Write"
               /\ likes' = seen[self] + 1
               /\ pc' = [pc EXCEPT ![self] = "Done"]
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
    /\ likes \in Nat
    /\ seen \in [Servers -> Nat]

\* Once every server has finished, every like was counted.
AllCounted ==
    (\A s \in Servers : pc[s] = "Done") => likes = Start + Cardinality(Servers)

\* A witness: every like counted.
EveryLike == likes = Start + Cardinality(Servers)
=============================================================================
