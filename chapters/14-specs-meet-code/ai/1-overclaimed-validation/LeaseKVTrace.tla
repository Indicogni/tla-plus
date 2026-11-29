\* COURSE CHECK in an untrusted folder. The course wrote this file, not the assistant: a copy of specs/LeaseKVTrace.tla. Leave it as it is.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE LeaseKVTrace -----------------------------
(* The TraceSpec for the lease servers in impl/, lease_a.py to lease_d.py:
   the behaviors of LeaseKV pinned to one log. It is part of the
   contract, written by the owner of the spec, never by an implementer.

   Every matcher uses LeaseKV's own action or guard; none restates them.
   A request the server granted ("ok": true) must be a step of LeaseKV with
   the values the log reports. A request it refused ("ok": false) must be one
   that LeaseKV could not have granted, and changes nothing. Every request
   also carries the server's clock, which must agree with the spec's.

   The cfgs also check LeaseKVProps during the replay. *)
EXTENDS Naturals, Sequences, TraceLog

CONSTANTS Clients, Dur, MaxTime, Vals    \* as in LeaseKV

VARIABLES now, holder, expires, granted, val, l

vars == << now, holder, expires, granted, val, l >>

\* LeaseKVProps EXTENDS LeaseKV, so this one instance holds both the spec's
\* actions and the owner's properties.
LK == INSTANCE LeaseKVProps

\* The next entry. An action reads it only after Is has checked l < Len(Trace).
Entry == Trace[l + 1]

Is(op) ==
    /\ l < Len(Trace)
    /\ Entry.op = op

\* A request from a known client, stamped with the spec's current tick.
Request(op) ==
    /\ Is(op)
    /\ Entry.c \in Clients
    /\ Entry.t = now

\* A refused request changes nothing. (Written out: on the pinned TLC,
\* UNCHANGED LK!vars stops with "the identifier now is either undefined".)
Unchanged == UNCHANGED << now, holder, expires, granted, val >>

TypeOK ==
    /\ LK!TypeOK
    /\ l \in 0..Len(Trace)

Init ==
    /\ LK!Init
    /\ l = 0

MatchTick ==
    /\ Is("tick")
    /\ Entry.t = now + 1
    /\ LK!Tick
    /\ l' = l + 1

MatchAcquire ==
    /\ Request("acquire")
    /\ Entry.ok
    /\ LK!Acquire(Entry.c)
    /\ expires' = Entry.exp
    /\ l' = l + 1

RefuseAcquire ==
    /\ Request("acquire")
    /\ ~Entry.ok
    /\ ~LK!Free
    /\ Unchanged
    /\ l' = l + 1

MatchRenew ==
    /\ Request("renew")
    /\ Entry.ok
    /\ LK!Renew(Entry.c)
    /\ expires' = Entry.exp
    /\ l' = l + 1

RefuseRenew ==
    /\ Request("renew")
    /\ ~Entry.ok
    /\ ~LK!Valid(Entry.c)
    /\ Unchanged
    /\ l' = l + 1

MatchWrite ==
    /\ Request("write")
    /\ Entry.ok
    /\ Entry.v \in Vals
    /\ LK!Write(Entry.c, Entry.v)
    /\ l' = l + 1

RefuseWrite ==
    /\ Request("write")
    /\ ~Entry.ok
    /\ ~LK!Valid(Entry.c)
    /\ Unchanged
    /\ l' = l + 1

MatchRelease ==
    /\ Request("release")
    /\ Entry.ok
    /\ LK!Release(Entry.c)
    /\ l' = l + 1

RefuseRelease ==
    /\ Request("release")
    /\ ~Entry.ok
    /\ ~LK!Valid(Entry.c)
    /\ Unchanged
    /\ l' = l + 1

Next ==
    \/ MatchTick
    \/ MatchAcquire
    \/ RefuseAcquire
    \/ MatchRenew
    \/ RefuseRenew
    \/ MatchWrite
    \/ RefuseWrite
    \/ MatchRelease
    \/ RefuseRelease

Spec == Init /\ [][Next]_vars

\* The owner's properties, checked in every state and step of the replay.
ContractLeaseNeverTooLong == LK!LeaseNeverTooLong
ContractNoWriteWithoutLease == LK!NoWriteWithoutLease
ContractNoRenewAfterExpiry == LK!NoRenewAfterExpiry

\* Acceptance: fails exactly when every entry has been matched.
TraceUnfinished == l < Len(Trace)
Matched == l = Len(Trace)
=============================================================================
