\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for the sharded-kv capstone. The grader copies this file to
   GateHidden.tla and checks it against the learner's ShardedKV. It reads the
   variables with the meanings the interface table in BRIEF.md gives them,
   and spells out its own sets rather than trusting the learner's. *)
EXTENDS ShardedKV

\* @lesson 05-05
HiddenTypes ==
    /\ owner \in [Keys -> Nodes]
    /\ version \in 0..MaxMoves
    /\ data \in [Nodes -> [Keys -> Vals \cup {0}]]
    /\ serving \in [Nodes -> SUBSET Keys]
    /\ installed \in [Nodes -> [Keys -> 0..MaxMoves]]
    /\ net \subseteq [key : Keys, from : Nodes, to : Nodes, val : Vals \cup {0}, ver : 1..MaxMoves]
    /\ pending \in [Clients -> [op : {"put"}, key : Keys, val : Vals]
                                \cup [op : {"get"}, key : Keys, val : {0}] \cup {None}]
    /\ reply \in [Clients -> [op : {"put", "get"}, key : Keys, val : Vals \cup {0}] \cup {None}]

\* A copy that has not landed yet.
Unlanded(m) == m.ver > installed[m.to][m.key]

\* Two nodes never answer for the same key.
\* @lesson 13-03
OneServer ==
    \A k \in Keys, n, p \in Nodes : (k \in serving[n] /\ k \in serving[p]) => n = p

\* A node answers for a key only if the shard map names it.
\* @lesson 13-03
ServerIsOwner == \A k \in Keys, n \in Nodes : k \in serving[n] => n = owner[k]

\* While a key's copy is in flight, nobody answers for it, the copy is
\* headed for the owner, and the sender's copy has not moved on.
\* @lesson 06-03
FrozenWhileMoving ==
    \A m \in net :
        Unlanded(m) =>
            /\ m.to = owner[m.key]
            /\ \A n \in Nodes : m.key \notin serving[n]
            /\ m.val = data[m.from][m.key]

\* At most one copy of a key is waiting to land.
\* @lesson 08-02
OneMoveAtATime ==
    \A m, q \in net : (Unlanded(m) /\ Unlanded(q) /\ m.key = q.key) => m = q

\* Versions never go backwards, at the controller or at a node.
\* @lesson 13-03
VersionsOnlyGrow ==
    [][/\ version' >= version
       /\ \A n \in Nodes, k \in Keys : installed'[n][k] >= installed[n][k]]_vars

\* Every request is answered.
\* @lesson 10-02
EveryRequestAnswered == \A c \in Clients : (pending[c] # None) ~> (pending[c] = None)

\* Every key that nobody serves is served again: every copy in flight lands.
\* @lesson 10-02
EveryMoveLands ==
    \A k \in Keys : (\A n \in Nodes : k \notin serving[n]) ~> (\E n \in Nodes : k \in serving[n])

\* The course's own mapping onto the atomic store. A lost write, a stale
\* read or a write that never lands shows up here as a step the atomic
\* store cannot take.
HiddenTruth(k) ==
    IF \E m \in net : m.key = k /\ Unlanded(m)
    THEN (CHOOSE m \in net : m.key = k /\ Unlanded(m)).val
    ELSE data[owner[k]][k]

HiddenAtomic == INSTANCE GateRef WITH store <- [k \in Keys |-> HiddenTruth(k)]

\* @lesson 11-03
HiddenRefines == HiddenAtomic!Spec

\* Under this mapping pending keeps its name, so this is the same formula as
\* EveryRequestAnswered; it is here because BRIEF.md promises the check.
\* @lesson 10-02
HiddenAtomicLiveness == HiddenAtomic!Liveness

\* A written value has moved to a new owner and is served there: the copy
\* that landed last at the key's owner carried a written value, and the
\* owner serves the key and holds that value. (Checking only the owner's
\* data would let a copy of the starting 0 land and a client write after.)
\* @lesson 11-02
WriteCarried ==
    \E m \in net :
        /\ m.val # 0
        /\ m.to = owner[m.key]
        /\ m.ver = installed[m.to][m.key]
        /\ m.key \in serving[m.to]
        /\ data[m.to][m.key] = m.val

\* A node gave a key away while a copy of that key it once installed is still
\* in the network and can arrive again: the old copy every version check
\* exists for. It takes two moves of one key. (An ignored arrival changes
\* nothing, so no state predicate can see the arrival itself.)
\* @lesson 08-02
StaleCopyLeft ==
    \E m \in net :
        /\ ~Unlanded(m)
        /\ m.key \notin serving[m.to]

\* A client is waiting on a key that nobody serves, because it is moving.
\* @lesson 09-04
WaitingOnMove ==
    \E c \in Clients :
        /\ pending[c] # None
        /\ \A n \in Nodes : pending[c].key \notin serving[n]

\* A read that saw the written value a move carried: the client's last answer
\* is a get of a key whose landed copy carried a written value, and the
\* answer is that value. A state cannot say whether the read came before or
\* after the move; it does say that a written value crossed and was read.
\* @lesson 11-02
ReadSeesCarriedWrite ==
    \E c \in Clients, m \in net :
        /\ reply[c] # None
        /\ reply[c].op = "get"
        /\ m.key = reply[c].key
        /\ m.val # 0
        /\ m.to = owner[m.key]
        /\ m.ver = installed[m.to][m.key]
        /\ m.key \in serving[m.to]
        /\ reply[c].val = m.val
=============================================================================
