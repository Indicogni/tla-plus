\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE SplitFetch ------------------------------
(* Evidence for the review answer, not a lesson model: the solution's
   PriceCache with its Fetch split into the two calls a web server makes. A
   miss at the cache hands out the fill token (Lease); a separate call then
   reads the database (Fetch). Everything else is the solution's. *)
EXTENDS Naturals

CONSTANTS
    Readers,    \* the web servers that read prices; the cfg uses two
    Prices      \* the prices the job may set; the cfg uses {1, 2}

Empty == 0      \* the cache holds no price (no real price is 0)

VARIABLES
    db,         \* the price in the database
    cache,      \* the cached price, or Empty
    job,        \* the pricing job: "idle", or "written" between its two steps
    reader,     \* each reader: "idle", "leased" between miss and fetch, or
                \* "fetched" between fetch and fill
    fetched,    \* the price each reader fetched from the database
    valid       \* each reader's fill token: TRUE from its miss until its fill or
                \* the next invalidation, whichever comes first

vars == << db, cache, job, reader, fetched, valid >>

TypeOK ==
    /\ db \in Prices
    /\ cache \in Prices \cup {Empty}
    /\ job \in {"idle", "written"}
    /\ reader \in [Readers -> {"idle", "leased", "fetched"}]
    /\ fetched \in [Readers -> Prices]
    /\ valid \in [Readers -> BOOLEAN]

\* The cache starts warm, holding the current price.
Init ==
    /\ db = 1
    /\ cache = 1
    /\ job = "idle"
    /\ reader = [r \in Readers |-> "idle"]
    /\ fetched = [r \in Readers |-> 1]
    /\ valid = [r \in Readers |-> FALSE]

\* The pricing job writes a new price to the database.
WritePrice(p) ==
    /\ job = "idle"
    /\ p # db
    /\ db' = p
    /\ job' = "written"
    /\ UNCHANGED << cache, reader, fetched, valid >>

\* ... and then deletes the cached copy. The delete also revokes every fill
\* token handed out before it, so no fetch from before the delete can fill.
Invalidate ==
    /\ job = "written"
    /\ cache' = Empty
    /\ job' = "idle"
    /\ valid' = [r \in Readers |-> FALSE]
    /\ UNCHANGED << db, reader, fetched >>

\* A reader misses the cache, and the cache hands it a fill token in the same
\* operation.
Lease(r) ==
    /\ reader[r] = "idle"
    /\ cache = Empty
    /\ reader' = [reader EXCEPT ![r] = "leased"]
    /\ valid' = [valid EXCEPT ![r] = TRUE]
    /\ UNCHANGED << db, cache, job, fetched >>

\* In a later call, the reader fetches the price from the database.
Fetch(r) ==
    /\ reader[r] = "leased"
    /\ fetched' = [fetched EXCEPT ![r] = db]
    /\ reader' = [reader EXCEPT ![r] = "fetched"]
    /\ UNCHANGED << db, cache, job, valid >>

\* The reader fills the cache with the price it fetched, if its token is
\* still good. The cache checks the token and stores the price in one
\* operation (a conditional set); a revoked token stores nothing.
Fill(r) ==
    /\ reader[r] = "fetched"
    /\ cache' = IF valid[r] THEN fetched[r] ELSE cache
    /\ reader' = [reader EXCEPT ![r] = "idle"]
    /\ valid' = [valid EXCEPT ![r] = FALSE]
    /\ UNCHANGED << db, job, fetched >>

Next ==
    \/ \E p \in Prices : WritePrice(p)
    \/ Invalidate
    \/ \E r \in Readers : Lease(r)
    \/ \E r \in Readers : Fetch(r)
    \/ \E r \in Readers : Fill(r)

Spec == Init /\ [][Next]_vars

\* Once nobody is mid-update, a cached price is the database's price.
Fresh ==
    (job = "idle" /\ cache # Empty /\ \A r \in Readers : reader[r] = "idle")
        => cache = db

\* Fresh again, checked also in states where a reader holds a token and has
\* not yet read the database: a leased reader is not mid-update.
FreshWhileLeased ==
    (job = "idle" /\ cache # Empty /\ \A r \in Readers : reader[r] # "fetched")
        => cache = db

\* Witness: the cache holds a price the job wrote, which needs a write, an
\* invalidation, a miss, a fetch and a fill.
NewPriceCached == cache = 2
=============================================================================
