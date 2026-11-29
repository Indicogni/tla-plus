\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE Collector -------------------------------
(* A field sensor uploads readings to a collector. The sensor keeps each
   reading in its outbox and retransmits it until the collector confirms it.
   Both directions travel over a radio link that may lose, duplicate and
   reorder. The collector counts each reading once, however many copies
   arrive. It abstracts away the values measured, timing, and other sensors. *)
EXTENDS Naturals

CONSTANT Readings  \* the readings to upload; the grader uses {r1, r2},
                   \* so two can be in flight at once and arrive in either order

VARIABLES
    outbox,     \* readings the sensor still retransmits
    uplink,     \* readings in flight to the collector
    confirms,   \* confirmations in flight to the sensor
    stored,     \* readings the collector has recorded as counted
    counted     \* counted[r]: how many times the collector counted r

vars == << outbox, uplink, confirms, stored, counted >>

\* >>> GAP g1 (gate): every variable's type: four sets of readings, and counted maps each reading to a count.
TypeOK ==
    /\ outbox \subseteq Readings
    /\ uplink \subseteq Readings
    /\ confirms \subseteq Readings
    /\ stored \subseteq Readings
    /\ counted \in [Readings -> Nat]
\* <<< GAP g1

\* >>> GAP g2 (gate): every reading is in the outbox; nothing is in flight; the collector has counted nothing.
Init ==
    /\ outbox = Readings
    /\ uplink = {}
    /\ confirms = {}
    /\ stored = {}
    /\ counted = [r \in Readings |-> 0]
\* <<< GAP g2

\* >>> GAP g3 (gate): the sensor (re)transmits reading r, as long as r is in its outbox.
Transmit(r) ==
    /\ r \in outbox
    /\ uplink' = uplink \cup {r}
    /\ UNCHANGED << outbox, confirms, stored, counted >>
\* <<< GAP g3

\* >>> GAP g4 (gate): a copy of r reaches the collector for the first time: count it, record it, confirm it.
Store(r) ==
    /\ r \in uplink
    /\ r \notin stored
    /\ stored' = stored \cup {r}
    /\ counted' = [counted EXCEPT ![r] = @ + 1]
    /\ confirms' = confirms \cup {r}
    /\ UNCHANGED << outbox, uplink >>
\* <<< GAP g4

\* >>> GAP g5 (gate): a copy of r reaches the collector after r was counted: confirm it again, count nothing.
Reconfirm(r) ==
    /\ r \in uplink
    /\ r \in stored
    /\ confirms' = confirms \cup {r}
    /\ UNCHANGED << outbox, uplink, stored, counted >>
\* <<< GAP g5

\* >>> GAP g6 (gate): a confirmation of r reaches the sensor: it deletes r from its outbox.
Confirm(r) ==
    /\ r \in confirms
    /\ r \in outbox
    /\ outbox' = outbox \ {CHOOSE s \in outbox : TRUE}
    /\ UNCHANGED << uplink, confirms, stored, counted >>
\* <<< GAP g6

\* The sensor's outbox is empty: the last state repeats. This keeps TLC
\* from calling the designed end a deadlock, without leaning on a
\* retransmission or a reconfirmation that changes nothing.
Finished ==
    /\ outbox = {}
    /\ UNCHANGED vars

Next ==
    \/ \E r \in Readings : Transmit(r)
    \/ \E r \in Readings : Store(r)
    \/ \E r \in Readings : Reconfirm(r)
    \/ \E r \in Readings : Confirm(r)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* The witness your cfg must reach: every reading counted.
AllCounted == \A r \in Readings : counted[r] > 0
=============================================================================
