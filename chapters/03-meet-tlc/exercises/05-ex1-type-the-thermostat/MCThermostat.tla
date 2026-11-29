\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCThermostat ----------------------------
(* The course's own check of your TypeOK. Its spec does not run the
   thermostat: every pairing of a temperature from -1 to Target + Band + 1
   with a heater value "on", "off", "of" or "auto" is an initial state, and
   nothing moves. In each, TypeOK must hold exactly when temp is a natural
   number and heater is "on" or "off". A TypeOK that forgets temp, rejects a
   temperature outside the comfort band, or rules out only the typo "of",
   fails here. Leave this file as it is. *)
EXTENDS Thermostat, Integers

\* Every pairing is a start; no step changes anything.
PoolSpec ==
    /\ temp \in -1..(Target + Band + 1)
    /\ heater \in {"on", "off", "of", "auto"}
    /\ [][UNCHANGED vars]_vars

TypeOKAsStated == TypeOK = (temp \in Nat /\ heater \in {"on", "off"})

\* Witness: the pool really holds a temperature that is not a natural number,
\* paired with a heater value TypeOK allows.
NegativeTemp == temp < 0 /\ heater = "off"
=============================================================================
