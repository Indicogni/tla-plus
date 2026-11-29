\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE RelayRestart -------------------------------
(* The relay with the hostile event its DECISIONS.md left out: the warehouse
   process restarts. Messages in flight and the bookings in the database
   survive a restart. Whether the dedup table survives is the design choice
   under test, so it is a constant: DurableSeen = TRUE keeps it in the same
   database as the bookings, FALSE keeps it in process memory, as the agent's
   build did.

   The durable case: with Apply one transaction and the dedup
   table in the same durable store, a restart loses nothing the model holds:
   an ack the process had not yet sent looks to everyone else exactly like
   Lose of that ack, which Relay already has. So under DurableSeen = TRUE,
   Restart changes only the history variable (RestartChangesOnlyHistory,
   checked in RelayRestart.cfg), and that cfg is RelayProps.cfg again by
   construction: a regression check of the tightened spec, not new evidence.
   The same holds for liveness (RelayRestart.live.cfg): Relay's fairness and
   EveryEventConfirmed ignore stuttering steps. A restart here is instant,
   so a warehouse that crash-loops and never serves is not in the model; it
   breaks the serving assumption behind Fairness instead. The new evidence
   is RelayRestart.volatile.cfg failing. *)
EXTENDS RelayProps

CONSTANTS
    DurableSeen  \* TRUE or FALSE; one cfg each

VARIABLES
    midFlight    \* history only: TRUE once the warehouse has restarted while
                 \* a booked event was still unconfirmed. Nothing reads it but
                 \* the witness, so it changes no behavior.

allVars == << vars, midFlight >>

Unconfirmed == {e \in Events : booked[e] = 1 /\ e \notin confirmed}

\* The warehouse restarts. A volatile dedup table comes back empty.
Restart ==
    /\ seen' = IF DurableSeen THEN seen ELSE {}
    /\ midFlight' = (midFlight \/ Unconfirmed # {})
    /\ UNCHANGED << net, booked, confirmed >>

\* Relay's actions, each leaving the history variable alone.
RSend(e)    == Send(e) /\ UNCHANGED midFlight
RApply(e)   == Apply(e) /\ UNCHANGED midFlight
RReack(e)   == Reack(e) /\ UNCHANGED midFlight
RConfirm(e) == Confirm(e) /\ UNCHANGED midFlight
RLose(m)    == Lose(m) /\ UNCHANGED midFlight
RFinished   == Finished /\ UNCHANGED midFlight

RestartInit ==
    /\ Init
    /\ midFlight = FALSE

RestartNext ==
    \/ \E e \in Events : RSend(e)
    \/ \E e \in Events : RApply(e)
    \/ \E e \in Events : RReack(e)
    \/ \E e \in Events : RConfirm(e)
    \/ \E m \in Msgs : RLose(m)
    \/ Restart
    \/ RFinished

RestartSpec == RestartInit /\ [][RestartNext]_allVars

\* Relay's fairness, unchanged. Restart has none: nothing forces a restart.
RestartFairSpec == RestartSpec /\ Fairness

\* Under DurableSeen = TRUE a restart is a stutter of Relay plus history.
RestartChangesOnlyHistory == [][Restart => UNCHANGED vars]_allVars

\* Witness: the warehouse restarted with a booking unconfirmed, and the relay
\* still finished the job. It needs a restart and every event delivered.
RecoveredAfterRestart ==
    /\ midFlight
    /\ confirmed = Events
==================================================================================
