\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE Permissions -----------------------------
(* Sharing a document. Each user holds a set of rights; anyone may pass on
   rights they hold, and the owner may take a guest's rights away. An audit
   log records the most recent shares as records. It abstracts away
   folders, groups, links and expiry. A new rule from the product team:
   nobody can write a document they cannot read. *)
EXTENDS Naturals, Sequences

CONSTANTS
    Owner,   \* the document's owner; the cfg uses the model value owner
    Guests,  \* everyone else; the cfg uses g1 and g2, so that a guest can
             \* pass a right on to another guest
    MaxLog   \* how many recent shares the log keeps; the cfg uses 2, enough
             \* to show one share following another

Rights == {"read", "write"}
Users == {Owner} \cup Guests

VARIABLES
    access,  \* access[u] is the set of rights user u holds
    log      \* the audit log: a sequence of records, the newest last

vars == << access, log >>

\* The set of every possible log record. Each one has three fields.
Entry == [from: Users, to: Users, rights: SUBSET Rights]

TypeOK ==
    /\ access \in [Users -> SUBSET Rights]
    /\ log \in Seq(Entry)
    /\ Len(log) <= MaxLog

Init ==
    /\ access = [u \in Users |-> IF u = Owner THEN Rights ELSE {}]
    /\ log = << >>

\* Append e to the log, dropping the oldest record when the log is full.
Record(e) ==
    IF Len(log) < MaxLog THEN Append(log, e) ELSE Append(Tail(log), e)

\* >>> GAP g1 (core): change Share so that no share leaves v able to write but not read.
\* User u passes the rights R on to user v.
Share(u, v, R) ==
    /\ u # v
    /\ R # {}
    /\ R \subseteq access[u]
    /\ "write" \in R => "read" \in R \cup access[v]
    /\ access' = [access EXCEPT ![v] = @ \cup R]
    /\ log' = Record([from |-> u, to |-> v, rights |-> R])
\* <<< GAP g1

\* The owner takes every right away from guest v. The log keeps its history.
Revoke(v) ==
    /\ access[v] # {}
    /\ access' = [access EXCEPT ![v] = {}]
    /\ UNCHANGED log

Next ==
    \/ \E u, v \in Users, R \in SUBSET Rights : Share(u, v, R)
    \/ \E v \in Guests : Revoke(v)

Spec == Init /\ [][Next]_vars

\* The product's rule: nobody can write a document they cannot read.
WriteNeedsRead == \A u \in Users : "write" \in access[u] => "read" \in access[u]

\* Witnesses: a guest can write, a guest can only read, the log holds a
\* share of write alone, given to someone who could already read, and the
\* very first share gives a guest both rights at once. Guests start with no
\* rights and only shares are logged, so a log of one entry is that share.
GuestWrites == \E g \in Guests : "write" \in access[g]
GuestReadsOnly == \E g \in Guests : access[g] = {"read"}
WriteTopUp == \E i \in DOMAIN log : log[i].rights = {"write"}
FirstShareBoth == Len(log) = 1 /\ log[1].rights = Rights
=============================================================================
