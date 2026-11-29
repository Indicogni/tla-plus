\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE ClassifyLabels ----------------------------
(* Evidence for classify items 6 and 9 of CP2. Two web servers each record
   one visit: they bump a page counter and a total under one label. Nothing
   else happens. Abstracted away: the requests, the pages, and the store. *)
EXTENDS Naturals

CONSTANT Servers   \* model values; the cfg uses {s1, s2}

(* --algorithm ClassifyLabels
variables
    page = 0,    \* visits to the page
    total = 0;   \* visits to the whole site

process server \in Servers
begin
  Visit: page := page + 1;
         total := total + 1;
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, page, total

vars == << pc, page, total >>

ProcSet == (Servers)

Init == (* Global variables *)
        /\ page = 0
        /\ total = 0
        /\ pc = [self \in ProcSet |-> "Visit"]

Visit(self) == /\ pc[self] = "Visit"
               /\ page' = page + 1
               /\ total' = total + 1
               /\ pc' = [pc EXCEPT ![self] = "Done"]

server(self) == Visit(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in Servers: server(self))
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

\* Item 9: no other process ever sees one counter bumped and not the other.
InStep == page = total

\* Witness: both servers have recorded their visit.
BothVisited == \A s \in Servers : pc[s] = "Done"
=============================================================================
