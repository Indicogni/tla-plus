\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE BakeryTray ------------------------------
(* An oven bakes numbered loaves onto a cooling tray with Slots places, and
   a shop assistant takes them off to sell, oldest first. The oven must
   wait while the tray is full; the assistant waits while it is empty. It
   abstracts away baking time, customers and money. *)
EXTENDS Naturals, Sequences

CONSTANTS
    Slots,   \* places on the tray; the cfg uses 2, so the tray can be full,
             \* empty, or neither
    Loaves   \* loaves in today's batch; the cfg uses 3, one more than
             \* Slots, so some runs fill the tray with a loaf still to bake

(* --algorithm BakeryTray
variables tray = <<>>, sold = <<>>;

process oven = "oven"
variables next = 1;
begin
  Bake: while next <= Loaves do
\* >>> GAP g1 (warm-up): the oven may put a loaf on the tray only while the tray has a free place.
          await TRUE;                        \* GAP
\* <<< GAP g1
          tray := Append(tray, next);
          next := next + 1;
        end while;
end process;

process assistant = "assistant"
begin
  Sell: while Len(sold) < Loaves do
          await Len(tray) > 0;
          sold := Append(sold, Head(tray));
          tray := Tail(tray);
        end while;
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, tray, sold, next

vars == << pc, tray, sold, next >>

ProcSet == {"oven"} \cup {"assistant"}

Init == (* Global variables *)
        /\ tray = <<>>
        /\ sold = <<>>
        (* Process oven *)
        /\ next = 1
        /\ pc = [self \in ProcSet |-> CASE self = "oven" -> "Bake"
                                        [] self = "assistant" -> "Sell"]

Bake == /\ pc["oven"] = "Bake"
        /\ IF next <= Loaves
              THEN /\ TRUE
                   /\ tray' = Append(tray, next)
                   /\ next' = next + 1
                   /\ pc' = [pc EXCEPT !["oven"] = "Bake"]
              ELSE /\ pc' = [pc EXCEPT !["oven"] = "Done"]
                   /\ UNCHANGED << tray, next >>
        /\ sold' = sold

oven == Bake

Sell == /\ pc["assistant"] = "Sell"
        /\ IF Len(sold) < Loaves
              THEN /\ Len(tray) > 0
                   /\ sold' = Append(sold, Head(tray))
                   /\ tray' = Tail(tray)
                   /\ pc' = [pc EXCEPT !["assistant"] = "Sell"]
              ELSE /\ pc' = [pc EXCEPT !["assistant"] = "Done"]
                   /\ UNCHANGED << tray, sold >>
        /\ next' = next

assistant == Sell

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == oven \/ assistant
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

TypeOK ==
    /\ tray \in Seq(1..Loaves)
    /\ sold \in Seq(1..Loaves)
    /\ next \in 1..(Loaves + 1)

\* The tray never holds more loaves than it has places.
FitsOnTray == Len(tray) <= Slots

\* Witnesses: the tray was full once, and every loaf was sold.
TrayFull == Len(tray) = Slots
AllSold == Len(sold) = Loaves
=============================================================================
