\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------------- MODULE MCRelay ----------------------------------
(* The refinement check: Relay implements RelayPromise. The promise's
   variables are not variables of the relay. The booking count is the
   warehouse's real count, and "delivered" is what the shop shows. *)
EXTENDS RelayProps

Promise == INSTANCE RelayPromise WITH times <- booked, delivered <- confirmed

\* Promise!Spec in three parts. PromiseInit and PromiseStep are its safety
\* half (MCRelay.cfg); PromiseLiveness is its liveness half, checked under
\* FairSpec (MCRelay.live.cfg).
PromiseInit == Promise!Init
PromiseStep == [][Promise!Next]_Promise!vars
PromiseLiveness == Promise!Liveness

\* Witness on the shadow: the abstract relay delivers every event.
ShadowAllDelivered == Promise!AllDelivered
==================================================================================
