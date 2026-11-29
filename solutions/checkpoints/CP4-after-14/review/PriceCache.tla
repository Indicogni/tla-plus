\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE PriceCache ------------------------------
(* The read-through cache in front of the catalogue database, for one
   product's price. A reader that finds the cache empty fetches the price
   from the database and fills the cache with it. The pricing job writes a
   new price to the database and then deletes the cached copy, so the next
   reader fetches the new one. Abstracted away: other products, expiry
   times, and the network between the services. *)
EXTENDS Naturals

CONSTANTS
    Readers,    \* the web servers that read prices; the cfg uses one
    Prices      \* the prices the job may set; the cfg uses {1, 2}

Empty == 0      \* the cache holds no price (no real price is 0)

VARIABLES
    db,         \* the price in the database
    cache,      \* the cached price, or Empty
    job,        \* the pricing job: "idle", or "written" between its two steps
    reader,     \* each reader: "idle", or "fetched" between fetch and fill
    fetched,    \* the price each reader fetched from the database
    valid       \* each reader's fill token: TRUE from its fetch until its fill or
                \* the next invalidation, whichever comes first

vars == << db, cache, job, reader, fetched, valid >>

TypeOK ==
    /\ db \in Prices
    /\ cache \in Prices \cup {Empty}
    /\ job \in {"idle", "written"}
    /\ reader \in [Readers -> {"idle", "fetched"}]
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

\* A reader misses the cache, takes a fill token, and fetches the price from
\* the database.
Fetch(r) ==
    /\ reader[r] = "idle"
    /\ cache = Empty
    /\ fetched' = [fetched EXCEPT ![r] = db]
    /\ reader' = [reader EXCEPT ![r] = "fetched"]
    /\ valid' = [valid EXCEPT ![r] = TRUE]
    /\ UNCHANGED << db, cache, job >>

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
