\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MessageLog -----------------------------
(* The repaired MessageLog from 15-ai4. Compaction removes only messages the
   consumer has processed, the unused variable delivered is gone, and
   NoLostMessage is about messages appended, so it can fail. *)
EXTENDS Naturals

CONSTANTS Msgs          \* message identifiers; the cfg uses {m1, m2}

VARIABLES
    appended,           \* messages ever appended
    log,                \* messages currently stored
    consumed            \* messages the consumer has processed

vars == << appended, log, consumed >>

TypeOK ==
    /\ appended \subseteq Msgs
    /\ log \subseteq Msgs
    /\ consumed \subseteq Msgs

Init ==
    /\ appended = {}
    /\ log = {}
    /\ consumed = {}

Append(m) ==
    /\ m \notin appended
    /\ appended' = appended \cup {m}
    /\ log' = log \cup {m}
    /\ UNCHANGED consumed

Consume(m) ==
    /\ m \in log
    /\ m \notin consumed
    /\ consumed' = consumed \cup {m}
    /\ UNCHANGED << appended, log >>

\* Compaction reclaims a log entry once the consumer has processed it.
Compact(m) ==
    /\ m \in log
    /\ m \in consumed
    /\ log' = log \ {m}
    /\ UNCHANGED << appended, consumed >>

Drained ==
    /\ appended = Msgs
    /\ log = {}
    /\ UNCHANGED vars

Next ==
    \/ \E m \in Msgs : Append(m)
    \/ \E m \in Msgs : Consume(m)
    \/ \E m \in Msgs : Compact(m)
    \/ Drained

Spec == Init /\ [][Next]_vars

NoLostMessage == appended \subseteq log \cup consumed

AllConsumed == consumed = Msgs
CompactedAfterUse == \E m \in consumed : m \notin log
=============================================================================
