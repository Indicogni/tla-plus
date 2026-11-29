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

\* Only the person who holds a booking can cancel it: any step that is a
\* Cancel(p, r, t) starts from a calendar that gives room r in slot t to p.
\* @lesson 05-02
OwnerCancels ==
    [][\A p \in People, r \in Rooms, t \in Slots : Cancel(p, r, t) => cal[r, t] = p]_vars

\* @lesson 05-02
CalendarShape == cal \in [Rooms \X Slots -> People \cup {Nobody}]

\* @lesson 05-03
HeldShape == held \in [People -> SUBSET (Rooms \X Slots)]

\* Your TypeOK, read on two charts that break it. StrayCal has a room's name
\* in every room calendar entry, where a person or Nobody belongs. Swapped
\* lists <<slot, room>> in a personal calendar instead of <<room, slot>>.
\* A TypeOK that accepts a broken chart fails one of them. TLC reports a
\* violation, or, for a TypeOK left as TRUE, "The invariant of ... is equal
\* to FALSE".
StrayCal == INSTANCE MeetingRooms
    WITH cal <- [x \in Rooms \X Slots |-> CHOOSE r \in Rooms : TRUE],
         held <- [p \in People |-> {}]
Swapped == INSTANCE MeetingRooms
    WITH cal <- [x \in Rooms \X Slots |-> Nobody],
         held <- [p \in People |-> {<<CHOOSE t \in Slots : TRUE, CHOOSE r \in Rooms : TRUE>>}]

\* @lesson 05-02
TypeOKRejectsStrayCal == ~ StrayCal!TypeOK

\* @lesson 05-03
TypeOKRejectsSwapped == ~ Swapped!TypeOK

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
