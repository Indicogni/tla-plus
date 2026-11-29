\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE AgentLeaseTrace ----------------------------
(* A TraceSpec for the lease service's logs, in the style of one written
   by the coding agent of lesson 14-06's scenario, from the same reading of
   the contract as implementation B. Provenance: curated, for exercise
   14-06-ex2.

   Each matcher restates the rule it checks. A refused request changes
   nothing, so the refusal matchers only check that nothing changed. *)
EXTENDS Naturals, Sequences, TraceLog

CONSTANTS Clients, Dur, MaxTime, Vals

VARIABLES now, holder, expires, granted, val, l

vars == << now, holder, expires, granted, val, l >>

LK == INSTANCE LeaseKVProps

Entry == Trace[l + 1]

Is(op) ==
    /\ l < Len(Trace)
    /\ Entry.op = op

Request(op) ==
    /\ Is(op)
    /\ Entry.c \in Clients
    /\ Entry.t = now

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
    /\ now' = Entry.t
    /\ UNCHANGED << holder, expires, granted, val >>
    /\ l' = l + 1

MatchAcquire ==
    /\ Request("acquire")
    /\ Entry.ok
    /\ holder = LK!Nobody \/ now >= expires
    /\ holder' = Entry.c
    /\ expires' = Entry.exp
    /\ granted' = now
    /\ UNCHANGED << now, val >>
    /\ l' = l + 1

\* The holder keeps its lease by renewing it.
MatchRenew ==
    /\ Request("renew")
    /\ Entry.ok
    /\ holder = Entry.c
    /\ expires' = Entry.exp
    /\ UNCHANGED << now, holder, granted, val >>
    /\ l' = l + 1

MatchWrite ==
    /\ Request("write")
    /\ Entry.ok
    /\ holder = Entry.c
    /\ now < expires
    /\ val' = Entry.v
    /\ UNCHANGED << now, holder, expires, granted >>
    /\ l' = l + 1

MatchRelease ==
    /\ Request("release")
    /\ Entry.ok
    /\ holder = Entry.c
    /\ now < expires
    /\ holder' = LK!Nobody
    /\ UNCHANGED << now, expires, granted, val >>
    /\ l' = l + 1

MatchRefused ==
    /\ l < Len(Trace)
    /\ Entry.op # "tick"
    /\ ~Entry.ok
    /\ Unchanged
    /\ l' = l + 1

Next ==
    \/ MatchTick
    \/ MatchAcquire
    \/ MatchRenew
    \/ MatchWrite
    \/ MatchRelease
    \/ MatchRefused

Spec == Init /\ [][Next]_vars

TraceUnfinished == l < Len(Trace)

\* >>> GAP g1 (core): bring the owner's three properties from LeaseKVProps into this module (through LK), without touching the matchers above.
\* The owner's properties, written by a human, checked during the replay.
ContractLeaseNeverTooLong == LK!LeaseNeverTooLong
ContractNoWriteWithoutLease == LK!NoWriteWithoutLease
ContractNoRenewAfterExpiry == LK!NoRenewAfterExpiry
\* <<< GAP g1
=============================================================================
