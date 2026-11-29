\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE RadioCheck ------------------------------
(* A morning radio check at a harbour. The control tower calls each station;
   a station that hears its call answers "loud and clear"; the tower ticks it
   off when it hears the answer. The air is a set of messages: nothing is lost
   here, and a message once sent can be heard any number of times. It
   abstracts away radio channels, noise and timing. *)
EXTENDS Naturals

CONSTANTS
    Stations    \* the stations; the cfg uses {pier, crane}, model values

VARIABLES
    air,        \* every message sent so far, as records
    ticked      \* the stations the tower has heard back from

vars == << air, ticked >>

Messages ==
    [type : {"call"}, to : Stations] \cup [type : {"clear"}, from : Stations]

TypeOK ==
    /\ air \subseteq Messages
    /\ ticked \subseteq Stations

Init ==
    /\ air = {}
    /\ ticked = {}

Call(s) ==
    /\ s \notin ticked
    /\ air' = air \cup {[type |-> "call", to |-> s]}
    /\ UNCHANGED ticked

\* >>> GAP g1 (core): station s hears a call addressed to it and answers "clear".
Answer(s) ==
    /\ [type |-> "call", to |-> s] \in air
    /\ air' = air \cup {[type |-> "clear", from |-> s]}
    /\ UNCHANGED ticked
\* <<< GAP g1

Hear(s) ==
    /\ [type |-> "clear", from |-> s] \in air
    /\ ticked' = ticked \cup {s}
    /\ UNCHANGED air

Next ==
    \/ \E s \in Stations : Call(s)
    \/ \E s \in Stations : Answer(s)
    \/ \E s \in Stations : Hear(s)

Spec == Init /\ [][Next]_vars

\* Radio discipline: a station speaks only after it has been called.
SpeakWhenCalled ==
    \A m \in air : m.type = "clear" => [type |-> "call", to |-> m.from] \in air

\* Witness: the tower has heard every station.
AllTicked == ticked = Stations
=============================================================================
