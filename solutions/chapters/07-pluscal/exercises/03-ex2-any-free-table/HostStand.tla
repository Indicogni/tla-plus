\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE HostStand ------------------------------
(* Restaurant hosts seat arriving parties. Each host has one party and
   seats it at a table in one step. The table plan, seated, says who sits
   where. It abstracts away table sizes, bookings and the bill. *)
EXTENDS Naturals

CONSTANTS
    Hosts,   \* the hosts, one party each; the cfg uses {h1, h2}, so two
             \* hosts can reach for the same table
    Tables,  \* the tables; the cfg uses {t1, t2}, one per party, so every
             \* party can be seated
    Nobody   \* a model value: nobody sits at the table

(* --algorithm HostStand
variables seated = [t \in Tables |-> Nobody];

process host \in Hosts
begin
\* >>> GAP g1 (core): this with picks any table, even an occupied one. Choose only among tables where nobody sits.
  Seat: with t \in {x \in Tables : seated[x] = Nobody} do
\* <<< GAP g1
          seated[t] := self;
        end with;
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, seated

vars == << pc, seated >>

ProcSet == (Hosts)

Init == (* Global variables *)
        /\ seated = [t \in Tables |-> Nobody]
        /\ pc = [self \in ProcSet |-> "Seat"]

Seat(self) == /\ pc[self] = "Seat"
              /\ \E t \in {x \in Tables : seated[x] = Nobody}:
                   seated' = [seated EXCEPT ![t] = self]
              /\ pc' = [pc EXCEPT ![self] = "Done"]

host(self) == Seat(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in Hosts: host(self))
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

TypeOK ==
    /\ seated \in [Tables -> Hosts \cup {Nobody}]
    /\ pc \in [Hosts -> {"Seat", "Done"}]

\* A host who has finished has a table with their party at it.
NobodyBumped ==
    \A h \in Hosts : pc[h] = "Done" => \E t \in Tables : seated[t] = h

\* A witness: every table is taken.
AllTablesTaken == \A t \in Tables : seated[t] # Nobody
=============================================================================
