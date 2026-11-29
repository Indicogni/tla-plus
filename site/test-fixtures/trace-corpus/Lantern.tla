\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE Lantern -----------------------------
(* A fixture for Trace Theater's parser, not course material: a lantern that
   keepers take turns to tend. Each cfg next to it makes TLC print one kind of
   trace (invariant, lasso, stuttering, deadlock), and its variables cover
   records, sets, functions and model values. *)
EXTENDS Naturals

CONSTANTS Keepers, MaxFuel

VARIABLES fuel, lit, duty, notes
vars == << fuel, lit, duty, notes >>

Init == /\ fuel = MaxFuel
        /\ lit = FALSE
        /\ duty = [k \in Keepers |-> "idle"]
        /\ notes = [last |-> "none", seen |-> {}]

Light(k) == /\ ~lit
            /\ fuel > 0
            /\ duty[k] = "idle"
            /\ lit' = TRUE
            /\ duty' = [duty EXCEPT ![k] = "tending"]
            /\ notes' = [notes EXCEPT !.last = "lit", !.seen = @ \cup {k}]
            /\ UNCHANGED fuel

Burn == /\ lit
        /\ fuel > 0
        /\ fuel' = fuel - 1
        /\ UNCHANGED << lit, duty, notes >>

Douse(k) == /\ lit
            /\ duty[k] = "tending"
            /\ lit' = FALSE
            /\ duty' = [duty EXCEPT ![k] = "idle"]
            /\ notes' = [notes EXCEPT !.last = "out"]
            /\ UNCHANGED fuel

Refill == /\ ~lit
          /\ fuel = 0
          /\ fuel' = MaxFuel
          /\ UNCHANGED << lit, duty, notes >>

NoRefillNext == \/ \E k \in Keepers : Light(k) \/ Douse(k)
                \/ Burn

Next == NoRefillNext \/ Refill

Spec == Init /\ [][Next]_vars
FairSpec == Spec /\ WF_vars(Next)
NoRefillSpec == Init /\ [][NoRefillNext]_vars

\* Wrong on purpose: a lit lantern can burn dry.
NeverDry == lit => fuel > 0

\* For lab data: every variable, plus a mark that TLC evaluates in each state
\* (labgen turns lab_bad_<Name> fields into marks, not variables).
LabView == [fuel |-> fuel, lit |-> lit, duty |-> duty, notes |-> notes,
            lab_bad_BurningDry |-> lit /\ fuel = 0]

\* Wrong on purpose under FairSpec: the keepers can light and douse forever.
EventuallyDry == <>(fuel = 0)
=============================================================================
