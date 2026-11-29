\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE EventFeed -------------------------------
(* One device's event stream into the ingest consumer. Events are numbered
   1, 2, 3, ... by the device. The transport keeps order: the device has a
   single connection, and after a reconnect it replays an earlier event, which
   arrives again behind everything sent before it. The consumer deduplicates
   with a high-water mark: it applies an event only if its number is above
   the last one it applied.

   Abstracted: event payloads, acknowledgements, other devices. Not modelled:
   loss. The transport retransmits, and a broken connection shows up here as
   a replay. *)
EXTENDS Naturals, Sequences

CONSTANTS
    N,          \* events the device sends; 3, so a replay can land between
                \* two newer events
    Cap,        \* most events in flight; 2
    MaxReplays  \* replays per behavior; 1

VARIABLES
    sent,       \* events sent so far: 1..sent
    chan,       \* events in flight, oldest first
    last,       \* consumer: the highest event number applied; 0 at first
    applied,    \* applied[e]: times the consumer applied event e
    replays,    \* replays so far
    dropped     \* events the consumer dropped as duplicates

vars == << sent, chan, last, applied, replays, dropped >>

TypeOK ==
    /\ sent \in 0..N
    /\ chan \in Seq(1..N)
    /\ last \in 0..N
    /\ applied \in [1..N -> Nat]
    /\ replays \in 0..MaxReplays
    /\ dropped \in Nat

Init ==
    /\ sent = 0
    /\ chan = << >>
    /\ last = 0
    /\ applied = [e \in 1..N |-> 0]
    /\ replays = 0
    /\ dropped = 0

\* The device sends its next event.
Send ==
    /\ sent < N
    /\ Len(chan) < Cap
    /\ sent' = sent + 1
    /\ chan' = Append(chan, sent + 1)
    /\ UNCHANGED << last, applied, replays, dropped >>

\* After a reconnect the device sends event k again, behind everything in flight.
Replay(k) ==
    /\ k \in 1..sent
    /\ replays < MaxReplays
    /\ Len(chan) < Cap
    /\ chan' = Append(chan, k)
    /\ replays' = replays + 1
    /\ UNCHANGED << sent, last, applied, dropped >>

\* The consumer takes the event at the front. Above the high-water mark: apply
\* it and raise the mark. At or below it: a duplicate, so drop it.
Consume ==
    /\ chan # << >>
    /\ LET e == Head(chan) IN
        IF e > last
           THEN /\ applied' = [applied EXCEPT ![e] = @ + 1]
                /\ last' = e
                /\ UNCHANGED dropped
           ELSE /\ dropped' = dropped + 1
                /\ UNCHANGED << applied, last >>
    /\ chan' = Tail(chan)
    /\ UNCHANGED << sent, replays >>

\* Everything sent and consumed.
Finished ==
    /\ sent = N
    /\ chan = << >>
    /\ UNCHANGED vars

Next ==
    \/ Send
    \/ \E k \in 1..N : Replay(k)
    \/ Consume
    \/ Finished

Spec == Init /\ [][Next]_vars

\* No event is applied twice.
AppliedOnce == \A e \in 1..N : applied[e] <= 1

\* No event is skipped: exactly the events up to the mark have been applied.
AppliedPrefix == \A e \in 1..N : applied[e] = IF e <= last THEN 1 ELSE 0

\* Witnesses: every event applied, and a replayed event dropped.
AllApplied == last = N
ReplayDropped == dropped > 0
=============================================================================
