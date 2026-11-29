\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE Sprinkler ------------------------------
(* A garden sprinkler with one valve and a few zones. The controller opens the
   valve on the current zone, closes it, and moves on to the next zone while
   the valve is closed. It abstracts away timers, pressure and the weather. *)
EXTENDS Naturals

CONSTANTS
    Zones   \* how many zones; the cfg uses 3, enough for the zone to wrap around

VARIABLES
    valve,  \* "open" or "closed"
    zone,   \* the zone the valve feeds now, 1..Zones
    watered \* the zones that have had water so far

vars == << valve, zone, watered >>

TypeOK ==
    /\ valve \in {"open", "closed"}
    /\ zone \in 1..Zones
    /\ watered \subseteq 1..Zones

Init ==
    /\ valve = "closed"
    /\ zone = 1
    /\ watered = {}

Open ==
    /\ valve = "closed"
    /\ valve' = "open"
    /\ watered' = watered \cup {zone}
    /\ UNCHANGED zone

Close ==
    /\ valve = "open"
    /\ valve' = "closed"
    /\ UNCHANGED << zone, watered >>

\* >>> GAP g1 (warm-up): moving on changes only the zone. Say what else stays put.
MoveOn ==
    /\ valve = "closed"
    /\ zone' = IF zone = Zones THEN 1 ELSE zone + 1
    /\ TRUE                                  \* GAP
\* <<< GAP g1

Next ==
    \/ Open
    \/ Close
    \/ MoveOn

Spec == Init /\ [][Next]_vars

\* Water only ever flows on a zone the controller has recorded as watered.
WetIsRecorded == valve = "open" => zone \in watered

\* A zone is recorded as watered only in a step that opens the valve on it.
RecordedOnlyWhenOpened == [][watered' # watered => valve' = "open"]_vars

\* Witness: every zone has had water, which takes every action.
AllWatered == watered = 1..Zones
=============================================================================
