\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE NearestElevator ---------------------------
(* A teammate's Elevator. It differs from specs/Elevator.tla in one marked
   place: the car heads for the nearest waiting floor instead of the oldest
   call, because "that is what real lifts do". *)
EXTENDS Naturals, Sequences, FiniteSets

CONSTANT Floors     \* the cfg uses 3: the smallest building where a call
                    \* can be passed over on the way to another one

VARIABLES
    floor,  \* the floor the car is at
    queue   \* the calls not yet answered, oldest first, no floor twice

vars == << floor, queue >>

\* The set of floors that appear in a sequence.
Range(s) == { s[i] : i \in 1..Len(s) }

\* Floor f has pressed its button and the car has not come yet.
Waiting(f) == f \in Range(queue)

TypeOK ==
    /\ floor \in 1..Floors
    /\ queue \in Seq(1..Floors)
    /\ Len(queue) <= Floors

Init ==
    /\ floor = 1
    /\ queue = << >>

\* Someone presses the button on floor f. A floor that is already waiting,
\* or where the car already is, adds nothing.
Call(f) ==
    /\ ~Waiting(f)
    /\ f # floor
    /\ queue' = Append(queue, f)
    /\ UNCHANGED floor

\* How many floors the car is from floor f.
Distance(f) == IF f > floor THEN f - floor ELSE floor - f

\* The call the car is heading for: the nearest one. The one changed place.
\* With three floors the only tie is at floor 2, between floors 1 and 3.
\* CHOOSE settles it the same way every time; TLC picks floor 1.
Target == CHOOSE f \in Range(queue) : \A g \in Range(queue) : Distance(f) <= Distance(g)

\* The car moves one floor toward its target.
Move ==
    /\ queue # << >>
    /\ Target # floor
    /\ floor' = IF Target > floor THEN floor + 1 ELSE floor - 1
    /\ UNCHANGED queue

\* The car reaches its target and answers that call.
Arrive ==
    /\ queue # << >>
    /\ Target = floor
    /\ queue' = SelectSeq(queue, LAMBDA g : g # floor)
    /\ UNCHANGED floor

Next ==
    \/ \E f \in 1..Floors : Call(f)
    \/ Move
    \/ Arrive

\* The last conjunct: the system does not stop while a real step is possible.
\* Call is part of Next, so when no floor is waiting it also makes someone
\* press a button.
Spec == Init /\ [][Next]_vars /\ WF_vars(Next)

\* Safety: a floor waits at most once, so the queue never outgrows the building.
NoDoubleCalls == Len(queue) = Cardinality(Range(queue))

\* Liveness: every call is answered, sooner or later.
EveryCallAnswered == \A f \in 1..Floors : Waiting(f) ~> ~Waiting(f)

\* The same, for every floor except the top one.
LowerCallsAnswered == \A f \in 1..(Floors - 1) : Waiting(f) ~> ~Waiting(f)

\* A teammate's attempt at "every call gets answered", written as a state
\* predicate. As a PROPERTY it says something about the first state only.
AllAnswered == queue = << >>

\* A second attempt, for the top floor. This one is temporal, but nothing
\* stands in front of the =>, so it too is a claim about the first state.
TopAnsweredNoBox == Waiting(Floors) => <>~Waiting(Floors)

\* Witnesses. The car reaches the top floor, which needs a call and two moves;
\* and the top floor waits behind an older call, the situation in which a
\* careless policy could pass it over.
CarAtTop == floor = Floors
TopWaitsBehindAnother == Len(queue) >= 2 /\ queue[2] = Floors
=============================================================================
