\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE BinTrace -------------------------------
(* Gate 14. The TraceSpec for the bin service's log (the format is in
   README.md): two storage bins, restocked, picked from, and moved between.
   Write TypeOK, Init and the three matchers. Keep every name. *)
EXTENDS Integers, Sequences

Bins == {"A", "B"}

\* The two shifts' logs, from logs/north.ndjson and logs/south.ndjson, written
\* out by `./tla validate --log <file> --emit`. Entry k is the file's k-th
\* record; the comment on the file's first line is not a record.
TraceNorth == <<
    [ev |-> "restock", bin |-> "A", qty |-> 3],
    [ev |-> "pick", bin |-> "A", qty |-> 1, left |-> 2],
    [ev |-> "move", from |-> "A", to |-> "B", qty |-> 2, left |-> 0],
    [ev |-> "restock", bin |-> "A", qty |-> 1],
    [ev |-> "pick", bin |-> "B", qty |-> 1, left |-> 1],
    [ev |-> "move", from |-> "B", to |-> "A", qty |-> 1, left |-> 0],
    [ev |-> "pick", bin |-> "A", qty |-> 2, left |-> 0],
    [ev |-> "restock", bin |-> "B", qty |-> 2]
    >>

TraceSouth == <<
    [ev |-> "restock", bin |-> "A", qty |-> 2],
    [ev |-> "restock", bin |-> "B", qty |-> 4],
    [ev |-> "pick", bin |-> "A", qty |-> 1, left |-> 1],
    [ev |-> "move", from |-> "B", to |-> "A", qty |-> 1, left |-> 3],
    [ev |-> "pick", bin |-> "A", qty |-> 1, left |-> 2],
    [ev |-> "move", from |-> "A", to |-> "B", qty |-> 2, left |-> 0],
    [ev |-> "pick", bin |-> "B", qty |-> 2, left |-> 3],
    [ev |-> "restock", bin |-> "A", qty |-> 1],
    [ev |-> "pick", bin |-> "A", qty |-> 2, left |-> -1],
    [ev |-> "move", from |-> "B", to |-> "A", qty |-> 4, left |-> -1]
    >>

\* The log your cfg checks. A cfg can switch logs with `CONSTANT Trace <- TraceSouth`.
Trace == TraceNorth

VARIABLES
    stock,      \* units in each bin
    l           \* log entries matched so far

vars == << stock, l >>

\* The next entry. Read it only after checking l < Len(Trace).
Entry == Trace[l + 1]

\* >>> GAP g1 (gate): TypeOK for stock and l.
TypeOK ==
    /\ stock \in [Bins -> Int]
    /\ l \in 0..Len(Trace)
\* <<< GAP g1

\* >>> GAP g2 (gate): both bins start empty, and nothing has been matched.
Init ==
    /\ stock = [b \in Bins |-> 0]
    /\ l = 0
\* <<< GAP g2

\* >>> GAP g3 (gate): match a restock entry.
Restock ==
    /\ l < Len(Trace)
    /\ Entry.ev = "restock"
    /\ Entry.bin \in Bins
    /\ stock' = [stock EXCEPT ![Entry.bin] = @ + Entry.qty]
    /\ l' = l + 1
\* <<< GAP g3

\* >>> GAP g4 (gate): match a pick entry.
Pick ==
    /\ l < Len(Trace)
    /\ Entry.ev = "pick"
    /\ Entry.bin \in Bins
    /\ Entry.qty <= stock[Entry.bin]
    /\ stock' = [stock EXCEPT ![Entry.bin] = @ - Entry.qty]
    /\ stock'[Entry.bin] = Entry.left
    /\ l' = l + 1
\* <<< GAP g4

\* >>> GAP g5 (gate): match a move entry.
Move ==
    /\ l < Len(Trace)
    /\ Entry.ev = "move"
    /\ Entry.from \in Bins
    /\ Entry.to \in Bins
    /\ Entry.from # Entry.to
    /\ Entry.qty <= stock[Entry.from]
    /\ stock' = [stock EXCEPT ![Entry.from] = @ - Entry.qty, ![Entry.to] = @ + Entry.qty]
    /\ stock'[Entry.from] = Entry.left
    /\ l' = l + 1
\* <<< GAP g5

Next ==
    \/ Restock
    \/ Pick
    \/ Move

Spec == Init /\ [][Next]_vars

\* Witness, supplied: the whole log was matched.
Accepted == l = Len(Trace)
=============================================================================
