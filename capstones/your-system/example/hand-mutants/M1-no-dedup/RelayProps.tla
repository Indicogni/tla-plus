\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE RelayProps --------------------------------
(* What the owner of the relay requires, stated over the spec's variables and
   never over its action names. PROPERTIES.md gives each one in English, with
   the mutant that kills it. *)
EXTENDS Relay, TLC

\* "Stock for an order is booked at most once, however often it is delivered."
AtMostOnce == \A e \in Events : booked[e] <= 1

\* "The shop shows an order as delivered only after the warehouse booked it."
NoConfirmWithoutBooking == \A e \in confirmed : booked[e] >= 1

\* "An order shown as delivered never goes back to pending."
ConfirmedStays == [][confirmed \subseteq confirmed']_vars

\* "Every order event is eventually shown as delivered." Needs FairSpec.
EveryEventConfirmed == \A e \in Events : <>(e \in confirmed)

\* Witnesses. AllConfirmed needs every event sent, booked, acked and
\* confirmed. AckLost needs the network to drop an ack after a booking: the
\* state from which only a repeat delivery and a re-ack can finish the job.
AllConfirmed == confirmed = Events
AckLost ==
    \E e \in Events :
        /\ e \in seen
        /\ e \notin confirmed
        /\ AckMsg(e) \notin net

\* Events are interchangeable: no action or property names one, orders them
\* or picks one with CHOOSE. The safety cfg with SYMMETRY uses this.
Perms == Permutations(Events)
==================================================================================
