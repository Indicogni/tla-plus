\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE VersionFill ------------------------------
(* Evidence for the review answer, not a lesson model: the agent's
   PriceCache with a version number on the price. The database bumps the
   version on every write; the job's delete leaves that version behind in
   the cache (a tombstone) when Tombstone is TRUE; a fill carries the
   version it fetched and is refused if the cache holds a newer one. Versions grow with every write,
   so the job may write at most MaxWrites times: a pass covers runs with at
   most that many price changes. *)
EXTENDS Naturals

CONSTANTS
    Readers,    \* the web servers that read prices; the cfgs use two
    Prices,     \* the prices the job may set; the cfgs use {1, 2}
    MaxWrites,  \* how many price changes the search covers; the cfgs use 3
    Tombstone   \* TRUE: the delete leaves the version behind; FALSE: it
                \* removes the key, version and all, as a plain delete does

Empty == 0      \* the cache holds no price (no real price is 0)

VARIABLES
    db,         \* the price in the database
    dbVer,      \* the version of the database's price
    cache,      \* the cached price, or Empty
    cacheVer,   \* the version the cache holds: of its price, or of the tombstone
    job,        \* the pricing job: "idle", or "written" between its two steps
    reader,     \* each reader: "idle", or "fetched" between fetch and fill
    fetched,    \* the price each reader fetched from the database
    fetchedVer  \* the version each reader fetched with it

vars == << db, dbVer, cache, cacheVer, job, reader, fetched, fetchedVer >>

TypeOK ==
    /\ db \in Prices
    /\ dbVer \in 0..MaxWrites
    /\ cache \in Prices \cup {Empty}
    /\ cacheVer \in 0..MaxWrites
    /\ job \in {"idle", "written"}
    /\ reader \in [Readers -> {"idle", "fetched"}]
    /\ fetched \in [Readers -> Prices]
    /\ fetchedVer \in [Readers -> 0..MaxWrites]

\* The cache starts warm, holding the current price.
Init ==
    /\ db = 1
    /\ dbVer = 0
    /\ cache = 1
    /\ cacheVer = 0
    /\ job = "idle"
    /\ reader = [r \in Readers |-> "idle"]
    /\ fetched = [r \in Readers |-> 1]
    /\ fetchedVer = [r \in Readers |-> 0]

\* The pricing job writes a new price, and the database bumps its version.
WritePrice(p) ==
    /\ job = "idle"
    /\ p # db
    /\ dbVer < MaxWrites
    /\ db' = p
    /\ dbVer' = dbVer + 1
    /\ job' = "written"
    /\ UNCHANGED << cache, cacheVer, reader, fetched, fetchedVer >>

\* ... and then deletes the cached copy, leaving the new version behind, or
\* nothing to compare against (version 0 is older than every fill).
Invalidate ==
    /\ job = "written"
    /\ cache' = Empty
    /\ cacheVer' = IF Tombstone THEN dbVer ELSE 0
    /\ job' = "idle"
    /\ UNCHANGED << db, dbVer, reader, fetched, fetchedVer >>

\* A reader misses the cache and fetches the price and its version.
Fetch(r) ==
    /\ reader[r] = "idle"
    /\ cache = Empty
    /\ fetched' = [fetched EXCEPT ![r] = db]
    /\ fetchedVer' = [fetchedVer EXCEPT ![r] = dbVer]
    /\ reader' = [reader EXCEPT ![r] = "fetched"]
    /\ UNCHANGED << db, dbVer, cache, cacheVer, job >>

\* The cache compares versions and stores the price in one operation; a fill
\* older than the version it holds stores nothing.
Fill(r) ==
    /\ reader[r] = "fetched"
    /\ IF fetchedVer[r] >= cacheVer
         THEN /\ cache' = fetched[r]
              /\ cacheVer' = fetchedVer[r]
         ELSE UNCHANGED << cache, cacheVer >>
    /\ reader' = [reader EXCEPT ![r] = "idle"]
    /\ UNCHANGED << db, dbVer, job, fetched, fetchedVer >>

Next ==
    \/ \E p \in Prices : WritePrice(p)
    \/ Invalidate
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
