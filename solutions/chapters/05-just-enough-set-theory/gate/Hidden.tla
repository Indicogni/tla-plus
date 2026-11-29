\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE GateHidden -----------------------------
(* Hidden checks for gate 05 (meeting rooms). The engine copies this file to
   GateHidden.tla and checks it against the learner's spec. *)
EXTENDS MeetingRooms

\* @lesson 05-02
CalendarsAgree ==
    \A r \in Rooms, t \in Slots, p \in People : cal[r, t] = p <=> <<r, t>> \in held[p]

\* @lesson 05-01
NoClash == \A p \in People, t \in Slots : Cardinality({r \in Rooms : cal[r, t] = p}) <= 1

\* @lesson 05-01
WithinQuota == \A p \in People : Cardinality(held[p]) <= Quota

\* @lesson 05-02
CalendarShape == cal \in [Rooms \X Slots -> People \cup {Nobody}]

\* @lesson 05-03
HeldShape == held \in [People -> SUBSET (Rooms \X Slots)]

\* @lesson 05-02
QuotaReached == \E p \in People : Cardinality(held[p]) = Quota

\* @lesson 05-02
RoomBookedAllDay == \E r \in Rooms : \A t \in Slots : cal[r, t] # Nobody

\* @lesson 05-01
TwoMeetingsAtOnce ==
    \E t \in Slots, r, s \in Rooms :
        /\ cal[r, t] # Nobody
        /\ cal[s, t] # Nobody
        /\ cal[r, t] # cal[s, t]
=============================================================================
