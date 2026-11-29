\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GarageTrace ------------------------------
(* Gate 14 twin. The TraceSpec for the garage controller's log (the format
   is in README.md): two levels of Cap spaces each, cars arriving, leaving,
   and being shifted between levels. Write TypeOK, Init and the three
   matchers. Keep every name. *)
EXTENDS Integers, Sequences

Levels == {1, 2}

Cap == 3

\* The two entrances' logs, from logs/east.ndjson and logs/west.ndjson,
\* written out by `./tla validate --log <file> --emit`. Entry k is the
\* file's k-th record; the comment on its first line is not a record.
TraceEast == <<
    [kind |-> "arrive", level |-> 1, free |-> 2],
    [kind |-> "arrive", level |-> 1, free |-> 1],
    [kind |-> "arrive", level |-> 2, free |-> 2],
    [kind |-> "shift", src |-> 1, dst |-> 2, free |-> 1],
    [kind |-> "leave", level |-> 2, free |-> 2],
    [kind |-> "arrive", level |-> 1, free |-> 1],
    [kind |-> "arrive", level |-> 1, free |-> 0],
    [kind |-> "leave", level |-> 1, free |-> 1]
    >>

TraceWest == <<
    [kind |-> "arrive", level |-> 1, free |-> 2],
    [kind |-> "arrive", level |-> 2, free |-> 2],
    [kind |-> "arrive", level |-> 2, free |-> 1],
    [kind |-> "shift", src |-> 1, dst |-> 2, free |-> 0],
    [kind |-> "leave", level |-> 2, free |-> 1],
    [kind |-> "arrive", level |-> 1, free |-> 2],
    [kind |-> "leave", level |-> 2, free |-> 3],
    [kind |-> "arrive", level |-> 2, free |-> 2],
    [kind |-> "arrive", level |-> 2, free |-> 1],
    [kind |-> "shift", src |-> 1, dst |-> 2, free |-> 0],
    [kind |-> "leave", level |-> 1, free |-> 4],
    [kind |-> "arrive", level |-> 2, free |-> -1],
    [kind |-> "shift", src |-> 2, dst |-> 1, free |-> -1]
    >>

\* The log your cfg checks. A cfg can switch logs with `CONSTANT Trace <- TraceWest`.
Trace == TraceEast

VARIABLES
    cars,       \* cars parked on each level
    l           \* log entries matched so far

vars == << cars, l >>

\* The next entry. Read it only after checking l < Len(Trace).
Entry == Trace[l + 1]

\* >>> GAP g1 (gate): TypeOK for cars and l.
TypeOK ==
    /\ cars \in [Levels -> Int]
    /\ l \in 0..Len(Trace)
\* <<< GAP g1

\* >>> GAP g2 (gate): the garage opens empty, and nothing has been matched.
Init ==
    /\ cars = [v \in Levels |-> 0]
    /\ l = 0
\* <<< GAP g2

\* >>> GAP g3 (gate): match an arrive entry.
Arrive ==
    /\ l < Len(Trace)
    /\ Entry.kind = "arrive"
    /\ Entry.level \in Levels
    /\ cars[Entry.level] < Cap
    /\ cars' = [cars EXCEPT ![Entry.level] = @ + 1]
    /\ Cap - cars'[Entry.level] = Entry.free
    /\ l' = l + 1
\* <<< GAP g3

\* >>> GAP g4 (gate): match a leave entry.
Leave ==
    /\ l < Len(Trace)
    /\ Entry.kind = "leave"
    /\ Entry.level \in Levels
    /\ cars[Entry.level] > 0
    /\ cars' = [cars EXCEPT ![Entry.level] = @ - 1]
    /\ Cap - cars'[Entry.level] = Entry.free
    /\ l' = l + 1
\* <<< GAP g4

\* >>> GAP g5 (gate): match a shift entry.
Shift ==
    /\ l < Len(Trace)
    /\ Entry.kind = "shift"
    /\ Entry.src \in Levels
    /\ Entry.dst \in Levels
    /\ Entry.src # Entry.dst
    /\ cars[Entry.src] > 0
    /\ cars[Entry.dst] < Cap
    /\ cars' = [cars EXCEPT ![Entry.src] = @ - 1, ![Entry.dst] = @ + 1]
    /\ Cap - cars'[Entry.dst] = Entry.free
    /\ l' = l + 1
\* <<< GAP g5

Next ==
    \/ Arrive
    \/ Leave
    \/ Shift

Spec == Init /\ [][Next]_vars

\* Witness, supplied: the whole log was matched.
Accepted == l = Len(Trace)
=============================================================================
