\* UNTRUSTED FIXTURE. Part of a course review exercise built around a teammate's flawed pull request. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE ReplicatedKV -----------------------------
(* A key-value store kept on a primary and a backup, with one client. A write
   takes three messages: the client's put to the primary, the primary's sync
   to the backup (a copy of its whole map), and the backup's ack to the
   client. The backup may crash and come back empty; the next sync refills
   it. The primary may fail, and then the backup takes over. It abstracts
   away reads, other clients, message loss and time. *)

CONSTANTS
    Keys,   \* the keys; the cfgs use two model values, so a sync that
            \* copies the whole map can change both keys at once
    Vals,   \* the values the client may write; the cfgs use two
    NoVal   \* a model value meaning "never written"

ASSUME NoVal \notin Vals

VARIABLES
    primary,    \* the primary's map from keys to values
    backup,     \* the backup's map
    net,        \* messages in flight, as a set; a receiver removes what it takes
    busy        \* TRUE while the client waits for the ack of its last put

vars == << primary, backup, net, busy >>

Empty == [k \in Keys |-> NoVal]

Maps == [Keys -> Vals \cup {NoVal}]

Messages ==
    [type : {"put"}, key : Keys, val : Vals]
        \cup [type : {"sync"}, map : Maps]
        \cup [type : {"ack"}]

TypeOK ==
    /\ primary \in Maps
    /\ backup \in Maps
    /\ net \subseteq Messages
    /\ busy \in BOOLEAN

Init ==
    /\ primary = Empty
    /\ backup = Empty
    /\ net = {}
    /\ busy = FALSE

\* Message 1. The client sends one put and waits for its ack.
ClientPut(k, v) ==
    /\ ~busy
    /\ net' = net \cup {[type |-> "put", key |-> k, val |-> v]}
    /\ busy' = TRUE
    /\ UNCHANGED << primary, backup >>

\* Message 2. The primary applies the put and sends the backup its whole map.
PrimaryApply ==
    \E m \in net :
        /\ m.type = "put"
        /\ primary' = [primary EXCEPT ![m.key] = m.val]
        /\ net' = (net \ {m}) \cup {[type |-> "sync", map |-> primary']}
        /\ UNCHANGED << backup, busy >>

\* Message 3. The backup installs the copy and acks to the client.
BackupApply ==
    \E m \in net :
        /\ m.type = "sync"
        /\ backup' = m.map
        /\ net' = (net \ {m}) \cup {[type |-> "ack"]}
        /\ UNCHANGED << primary, busy >>

\* The client takes the ack and may write again.
ClientAck ==
    \E m \in net :
        /\ m.type = "ack"
        /\ net' = net \ {m}
        /\ busy' = FALSE
        /\ UNCHANGED << primary, backup >>

\* The backup restarts as Empty, with every key back to NoVal.
BackupCrash ==
    /\ backup # Empty
    /\ backup' = Empty
    /\ UNCHANGED << primary, net, busy >>

\* The primary fails and the backup takes over as primary; a fresh, empty
\* backup joins. Messages in flight go to whoever now holds each role. An
\* empty backup is never promoted: it would come up with no data at all.
Failover ==
    /\ backup # Empty
    /\ primary' = backup
    /\ backup' = Empty
    /\ UNCHANGED << net, busy >>

Next ==
    \/ \E k \in Keys, v \in Vals : ClientPut(k, v)
    \/ PrimaryApply
    \/ BackupApply
    \/ ClientAck
    \/ BackupCrash
    \/ Failover

Spec == Init /\ [][Next]_vars

\* Witness: the backup holds a value for every key.
BackupFull == \A k \in Keys : backup[k] # NoVal
=============================================================================
