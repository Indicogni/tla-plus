\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE DoubleDelete -----------------------------
(* Evidence for the review answer, not a lesson model: the teammate's
   cache with a "delayed double delete". The pricing job deletes the cached
   copy, waits, and deletes it again. Everything else is the teammate's. *)
EXTENDS Naturals

CONSTANTS
    Readers,    \* the web servers that read prices; the cfg uses one
    Prices      \* the prices the job may set; the cfg uses {1, 2}

Empty == 0      \* the cache holds no price (no real price is 0)

VARIABLES
    db,         \* the price in the database
    cache,      \* the cached price, or Empty
    job,        \* the pricing job: "idle", "written", then "deleted" between its deletes
    reader,     \* each reader: "idle", or "fetched" between fetch and fill
    fetched     \* the price each reader fetched from the database

vars == << db, cache, job, reader, fetched >>

TypeOK ==
    /\ db \in Prices
    /\ cache \in Prices \cup {Empty}
    /\ job \in {"idle", "written", "deleted"}
    /\ reader \in [Readers -> {"idle", "fetched"}]
    /\ fetched \in [Readers -> Prices]

\* The cache starts warm, holding the current price.
Init ==
    /\ db = 1
    /\ cache = 1
    /\ job = "idle"
    /\ reader = [r \in Readers |-> "idle"]
    /\ fetched = [r \in Readers |-> 1]

\* The pricing job writes a new price to the database.
WritePrice(p) ==
    /\ job = "idle"
    /\ p # db
    /\ db' = p
    /\ job' = "written"
    /\ UNCHANGED << cache, reader, fetched >>

\* ... deletes the cached copy ...
Invalidate ==
    /\ job = "written"
    /\ cache' = Empty
    /\ job' = "deleted"
    /\ UNCHANGED << db, reader, fetched >>

\* ... and, a little later, deletes it again.
DeleteAgain ==
    /\ job = "deleted"
    /\ cache' = Empty
    /\ job' = "idle"
    /\ UNCHANGED << db, reader, fetched >>

\* A reader misses the cache and fetches the price from the database.
Fetch(r) ==
    /\ reader[r] = "idle"
    /\ cache = Empty
    /\ fetched' = [fetched EXCEPT ![r] = db]
    /\ reader' = [reader EXCEPT ![r] = "fetched"]
    /\ UNCHANGED << db, cache, job >>

\* The reader fills the cache with the price it fetched.
Fill(r) ==
    /\ reader[r] = "fetched"
    /\ cache' = fetched[r]
    /\ reader' = [reader EXCEPT ![r] = "idle"]
    /\ UNCHANGED << db, job, fetched >>

Next ==
    \/ \E p \in Prices : WritePrice(p)
    \/ Invalidate
    \/ DeleteAgain
    \/ \E r \in Readers : Fetch(r)
    \/ \E r \in Readers : Fill(r)

Spec == Init /\ [][Next]_vars

\* Once nobody is mid-update, a cached price is the database's price.
Fresh ==
    (job = "idle" /\ cache # Empty /\ \A r \in Readers : reader[r] = "idle")
        => cache = db

\* Witness: the cache holds a price the job wrote, which needs a write, an
\* invalidation, a fetch and a fill.
NewPriceCached == cache = 2
=============================================================================
