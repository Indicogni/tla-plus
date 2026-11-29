\* UNTRUSTED FIXTURE. Part of a course review exercise built around a teammate's flawed pull request. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE CacheFill -------------------------------
(* Read-through cache in front of a database. A reader that misses the cache
   fetches the value from the database and then fills the cache with it. A
   writer updates the database and invalidates the cache. Entries may be
   evicted at any time. One key, one reader, one writer; values are a
   version counter. *)
EXTENDS Naturals

CONSTANT MaxVersion     \* last version the writer produces; the cfg uses 2

Empty == MaxVersion + 1 \* the cache holds no value

VARIABLES
    db,                 \* the version in the database
    cache,              \* the version in the cache, or Empty
    rpc,                \* reader: "idle" or "fetched"
    fetched             \* the version the reader fetched

vars == << db, cache, rpc, fetched >>

TypeOK ==
    /\ db \in 0..MaxVersion
    /\ cache \in 0..MaxVersion \cup {Empty}
    /\ rpc \in {"idle", "fetched"}
    /\ fetched \in 0..MaxVersion

Init ==
    /\ db = 0
    /\ cache = Empty
    /\ rpc = "idle"
    /\ fetched = 0

\* Cache miss: the reader fetches the current version from the database.
Fetch ==
    /\ rpc = "idle"
    /\ cache = Empty
    /\ fetched' = db
    /\ rpc' = "fetched"
    /\ UNCHANGED << db, cache >>

\* The reader stores what it fetched in the cache.
Fill ==
    /\ rpc = "fetched"
    /\ cache' = fetched
    /\ rpc' = "idle"
    /\ UNCHANGED << db, fetched >>

\* The writer updates the database and invalidates the cache.
Write ==
    /\ db < MaxVersion
    /\ db' = db + 1
    /\ cache' = Empty
    /\ UNCHANGED << rpc, fetched >>

\* The cache drops its entry.
Evict ==
    /\ cache # Empty
    /\ cache' = Empty
    /\ UNCHANGED << db, rpc, fetched >>

Next ==
    \/ Fetch
    \/ Fill
    \/ Write
    \/ Evict

Spec == Init /\ [][Next]_vars

\* A cached value is never older than the database.
Coherent == cache = Empty \/ cache = db

\* Witness: the cache holds the newest version.
FreshHit == cache = MaxVersion
=============================================================================
