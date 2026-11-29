\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE RelayRestartTrace ------------------------------
(* The TraceSpec of the tightened contract: RelayRestart pinned to a log whose
   logging plan has a "restart" record. As in RelayTrace, there is no matcher
   for Lose: the matched actions mention the network only to ask that a
   message is in it or to add one, so the replay may keep every message ever
   sent. The owner's properties are checked during the replay, as in
   RelayTrace: a guard against a later edit, and the check that catches the
   second booking when the spec itself allows it (the volatile cfg). *)
EXTENDS Naturals, Sequences, TraceLog

CONSTANTS
    Events,       \* the ids that appear in the log
    DurableSeen   \* as in RelayRestart; one cfg each

VARIABLES net, seen, booked, confirmed, midFlight, l

vars == << net, seen, booked, confirmed, midFlight, l >>

R == INSTANCE RelayRestart

\* The next entry. An action reads it only after checking l < Len(Trace).
Entry == Trace[l + 1]

IsOp(op) ==
    /\ l < Len(Trace)
    /\ Entry.op = op

Is(op) ==
    /\ IsOp(op)
    /\ Entry.id \in Events

TypeOK ==
    /\ R!TypeOK
    /\ midFlight \in BOOLEAN
    /\ l \in 0..Len(Trace)

Init ==
    /\ R!RestartInit
    /\ l = 0

MatchSend ==
    /\ Is("send")
    /\ R!RSend(Entry.id)
    /\ l' = l + 1

MatchApply ==
    /\ Is("apply")
    /\ R!RApply(Entry.id)
    /\ l' = l + 1

MatchDuplicate ==
    /\ Is("duplicate")
    /\ R!RReack(Entry.id)
    /\ l' = l + 1

MatchConfirm ==
    /\ Is("confirm")
    /\ R!RConfirm(Entry.id)
    /\ l' = l + 1

\* "restart": the warehouse process came back up.
MatchRestart ==
    /\ IsOp("restart")
    /\ R!Restart
    /\ l' = l + 1

Next ==
    \/ MatchSend
    \/ MatchApply
    \/ MatchDuplicate
    \/ MatchConfirm
    \/ MatchRestart

Spec == Init /\ [][Next]_vars

ContractAtMostOnce == R!AtMostOnce
ContractNoConfirmWithoutBooking == R!NoConfirmWithoutBooking
ContractConfirmedStays == R!ConfirmedStays

\* Acceptance: fails exactly when every entry has been matched.
TraceUnfinished == l < Len(Trace)
====================================================================================
