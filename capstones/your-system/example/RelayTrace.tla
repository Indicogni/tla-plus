\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------------- MODULE RelayTrace ----------------------------------
(* The TraceSpec for a relay build: the behaviors of Relay pinned to one log.
   It is part of the contract, written by the owner of the spec, never by an
   implementer. Every matcher uses Relay's own action; none restates it.

   The log has no entry for a lost message: the code cannot see a loss. There
   is no matcher for Lose, and none is needed. The four matched actions
   mention the network only to ask that a message is in it or to add one, and
   Lose only removes messages, so a log that some lossy behavior of Relay
   explains is also explained by the same steps with the losses left out.
   The replay keeps every message ever sent.

   The cfgs also check the owner's properties during the replay. They are a
   guard against a later edit to this module, not a second line of evidence:
   every matcher is an action of Relay, and RelayProps.cfg found no behavior
   of Relay that breaks them (DECISIONS.md, Bounds, says why its three events
   stand for any ids), so a log that breaks one is rejected first as an entry
   no action matches. *)
EXTENDS Naturals, Sequences, TraceLog

CONSTANTS Events    \* as in Relay; the trace cfgs use the ids that appear in the log

VARIABLES net, seen, booked, confirmed, l

vars == << net, seen, booked, confirmed, l >>

\* RelayProps EXTENDS Relay, so this one instance holds both the spec's
\* actions and the owner's properties.
R == INSTANCE RelayProps

\* The next entry. An action reads it only after Is has checked l < Len(Trace).
Entry == Trace[l + 1]

Is(op) ==
    /\ l < Len(Trace)
    /\ Entry.op = op
    /\ Entry.id \in Events

TypeOK ==
    /\ R!TypeOK
    /\ l \in 0..Len(Trace)

Init ==
    /\ R!Init
    /\ l = 0

\* "send": the shop sent (or resent) the event.
MatchSend ==
    /\ Is("send")
    /\ R!Send(Entry.id)
    /\ l' = l + 1

\* "apply": the warehouse committed a booking and sent the ack.
MatchApply ==
    /\ Is("apply")
    /\ R!Apply(Entry.id)
    /\ l' = l + 1

\* "duplicate": the warehouse acked a repeat without booking.
MatchDuplicate ==
    /\ Is("duplicate")
    /\ R!Reack(Entry.id)
    /\ l' = l + 1

\* "confirm": the shop received an ack and shows the event as delivered.
MatchConfirm ==
    /\ Is("confirm")
    /\ R!Confirm(Entry.id)
    /\ l' = l + 1

Next ==
    \/ MatchSend
    \/ MatchApply
    \/ MatchDuplicate
    \/ MatchConfirm

Spec == Init /\ [][Next]_vars

\* The owner's properties, checked in every state and step of the replay.
ContractAtMostOnce == R!AtMostOnce
ContractNoConfirmWithoutBooking == R!NoConfirmWithoutBooking
ContractConfirmedStays == R!ConfirmedStays

\* Acceptance: fails exactly when every entry has been matched.
TraceUnfinished == l < Len(Trace)
==================================================================================
