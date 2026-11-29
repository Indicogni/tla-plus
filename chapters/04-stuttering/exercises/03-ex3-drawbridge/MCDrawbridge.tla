\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCDrawbridge ------------------------------
(* The course's checks of your drawbridge, each on your Spec with one step
   added. Two hurried operators move the bridge while the gates are open on
   one side of the step: a BridgeBehindGates that states the rule, "the
   gates are closed before the move and after it", must catch both. A
   careless operator lifts the bridge with the gates open, which RoadSafe
   must catch, and a boat squeezes into a full queue, which TypeOK must
   catch. A waiting boat turns back: that breaks no rule, so all three
   must hold. Last, the README's rules for each action are checked on your
   own Init and Next. Leave this file as it is. *)
EXTENDS Drawbridge

\* The bridge comes down and the gates open, in one step.
LowerAndOpen ==
    /\ bridge = "up"
    /\ bridge' = "down"
    /\ gates' = "open"
    /\ UNCHANGED boats

\* The gates close and the bridge lifts, in one step.
CloseAndRaise ==
    /\ bridge = "down"
    /\ gates = "open"
    /\ boats > 0
    /\ bridge' = "up"
    /\ gates' = "closed"
    /\ UNCHANGED boats

LowerSpec == Init /\ [][Next \/ LowerAndOpen]_vars
RaiseSpec == Init /\ [][Next \/ CloseAndRaise]_vars

\* The bridge lifts with the gates still open.
RaiseOpen ==
    /\ bridge = "down"
    /\ gates = "open"
    /\ boats > 0
    /\ bridge' = "up"
    /\ UNCHANGED << gates, boats >>

OpenSpec == Init /\ [][Next \/ RaiseOpen]_vars

\* One more boat squeezes into a full queue.
Squeeze ==
    /\ boats = MaxBoats
    /\ boats' = boats + 1
    /\ UNCHANGED << bridge, gates >>

SqueezeSpec == Init /\ [][Next \/ Squeeze]_vars

\* A waiting boat gives up and turns back. The bridge and gates stay put.
TurnBack ==
    /\ boats > 0
    /\ boats' = boats - 1
    /\ UNCHANGED << bridge, gates >>

TurnBackSpec == Init /\ [][Next \/ TurnBack]_vars

\* ---------------------------------------------------------------------------
\* The README's rules for your Init and actions, checked on your Init and
\* Next with no step added (MCDrawbridge.rules.cfg). Each states one rule.

\* Boats arrive one at a time and pass one at a time.
BoatsOneAtATime == [][boats' \in {boats - 1, boats, boats + 1}]_boats

\* A boat leaves the queue only under a lifted bridge.
BoatsPassUnderLiftedBridge == [][boats' < boats => bridge = "up"]_boats

\* The gates open only while the bridge is down.
GatesOpenOverLoweredBridge ==
    [][gates' = "open" => bridge = "down" /\ bridge' = "down"]_gates

\* The bridge lifts only with the gates closed and a boat waiting.
LiftsForABoat == [][bridge' = "up" => gates = "closed" /\ boats > 0]_bridge

\* The bridge comes down on its own step: nothing else changes in it.
LowersAlone == [][bridge' = "down" => UNCHANGED << gates, boats >>]_bridge

\* Two rules say what may happen, not what must not, so they are invariants
\* built on ENABLED: a box allows a step but never requires one. The gates
\* can close whenever they are open, and a boat can arrive whenever there is
\* room, each in a step that changes nothing else.
GatesCanClose ==
    gates = "open" =>
        ENABLED (Next /\ gates' = "closed" /\ UNCHANGED << bridge, boats >>)

BoatCanArrive ==
    boats < MaxBoats =>
        ENABLED (Next /\ boats' = boats + 1 /\ UNCHANGED << bridge, gates >>)

\* The bridge starts down, with the gates open and no boat waiting. Every
\* state your Init allows is an initial state, so this invariant sees each
\* of them; in any other state it is true whatever the state.
StartsReady == Init => (bridge = "down" /\ gates = "open" /\ boats = 0)

RulesSpec == Init /\ [][Next]_vars
=============================================================================
