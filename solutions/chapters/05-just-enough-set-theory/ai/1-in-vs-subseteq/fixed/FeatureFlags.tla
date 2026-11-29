\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE FeatureFlags ----------------------------
(* The repaired feature-flag service. Any combination of flags may be
   switched on; the service refuses a change that would switch on both flags
   of the conflicting pair. The AI's version tested the pair with \in, which
   asks whether the pair is one of the flags; a pair of flags is a set, so
   both tests now use \subseteq. It abstracts away users, rollout
   percentages and who flips the flags. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Flags,        \* every flag the service knows
    Conflicting   \* the two flags that must never be on together

ASSUME Conflicting \in SUBSET Flags

VARIABLES
    enabled       \* the flags currently switched on

vars == << enabled >>

TypeOK == enabled \in SUBSET Flags

Init == enabled = {}

\* Switch flag f on, unless that would switch on the conflicting pair.
TurnOn(f) ==
    /\ f \notin enabled
    /\ ~(Conflicting \subseteq enabled \cup {f})
    /\ enabled' = enabled \cup {f}

TurnOff(f) ==
    /\ f \in enabled
    /\ enabled' = enabled \ {f}

Next ==
    \/ \E f \in Flags : TurnOn(f)
    \/ \E f \in Flags : TurnOff(f)

Spec == Init /\ [][Next]_vars

\* The requirement: the conflicting pair is never on together.
NoConflict == ~(Conflicting \subseteq enabled)

\* Helper predicates, used as witnesses.
SomeFlagOn == enabled # {}
TwoFlagsOn == Cardinality(enabled) = 2
=============================================================================
