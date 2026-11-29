\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE MCInventoryLedger -------------------------
(* The course's own check of your Total. A clerk moves units on and off the
   shelves and never writes anything in the ledger, so the ledger stays at 0
   while the shelves fill. A Total that really counts the shelves makes
   LedgerMatches fail here. One that passes here does not look at the
   shelves. Leave this file as it is. *)
EXTENDS InventoryLedger

\* Receive and Ship without the ledger entries.
ForgetfulReceive(b) ==
    /\ qty[b] < Cap
    /\ qty' = [qty EXCEPT ![b] = @ + 1]
    /\ UNCHANGED ledger

ForgetfulShip(b) ==
    /\ qty[b] > 0
    /\ qty' = [qty EXCEPT ![b] = @ - 1]
    /\ UNCHANGED ledger

ForgetfulNext ==
    \/ \E b \in Bins : ForgetfulReceive(b)
    \/ \E b \in Bins : ForgetfulShip(b)

ForgetfulSpec == Init /\ [][ForgetfulNext]_vars
=============================================================================
