\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE CoffeePass ------------------------------
(* A barista makes the orders of one rush, numbered, and puts each cup on
   the pass, a counter with room for Room cups. A runner takes cups from
   the pass to the tables, oldest first. The barista stops after the last
   order. It abstracts away tables, milk and the till. *)
EXTENDS Naturals, Sequences

CONSTANTS
    Room,    \* cups the pass holds; the cfg uses 2, so the pass can fill up
    Orders   \* orders in the rush; the cfg uses 3, one more than Room

(* --algorithm CoffeePass
variables pass = <<>>, served = <<>>;

process barista = "barista"
variables next = 1;
begin
  Brew: while next <= Orders do
          await Len(pass) < Room;
          pass := Append(pass, next);
          next := next + 1;
        end while;
end process;

process runner = "runner"
begin
\* >>> GAP g1 (core): the runner should stop once every order of the rush has been served, not wait for cups that will never come.
  Run:  while TRUE do                        \* GAP
\* <<< GAP g1
          await Len(pass) > 0;
          served := Append(served, Head(pass));
          pass := Tail(pass);
        end while;
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, pass, served, next

vars == << pc, pass, served, next >>

ProcSet == {"barista"} \cup {"runner"}

Init == (* Global variables *)
        /\ pass = <<>>
        /\ served = <<>>
        (* Process barista *)
        /\ next = 1
        /\ pc = [self \in ProcSet |-> CASE self = "barista" -> "Brew"
                                        [] self = "runner" -> "Run"]

Brew == /\ pc["barista"] = "Brew"
        /\ IF next <= Orders
              THEN /\ Len(pass) < Room
                   /\ pass' = Append(pass, next)
                   /\ next' = next + 1
                   /\ pc' = [pc EXCEPT !["barista"] = "Brew"]
              ELSE /\ pc' = [pc EXCEPT !["barista"] = "Done"]
                   /\ UNCHANGED << pass, next >>
        /\ UNCHANGED served

barista == Brew

Run == /\ pc["runner"] = "Run"
       /\ Len(pass) > 0
       /\ served' = Append(served, Head(pass))
       /\ pass' = Tail(pass)
       /\ pc' = [pc EXCEPT !["runner"] = "Run"]
       /\ next' = next

runner == Run

Next == barista \/ runner

Spec == Init /\ [][Next]_vars

\* END TRANSLATION

TypeOK ==
    /\ pass \in Seq(1..Orders)
    /\ served \in Seq(1..Orders)
    /\ next \in 1..(Orders + 1)

\* Cups reach the tables in order: none skipped, none served twice.
InOrder == \A i \in 1..Len(served) : served[i] = i

\* Witnesses: the pass was full once, every order was served, and both
\* processes finished.
PassFull == Len(pass) = Room
AllServed == Len(served) = Orders
RushOver == \A p \in ProcSet : pc[p] = "Done"
=============================================================================
