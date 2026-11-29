\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE ShardedKVProps ----------------------------
(* Your properties for the sharded store: the owner's requirements, the
   refinement mapping onto the atomic store in GateRef.tla, and the symmetry
   you argue for. The grader (./tla check --capstone sharded-kv, BRIEF.md)
   checks Safety and Liveness on your spec, on the reference spec and on
   every mutant, and Ref!Spec and Ref!Liveness on your spec. The cfgs next
   to this file check them on your spec and on three proposals. *)
EXTENDS ShardedKV, TLC

\* >>> GAP g1 (capstone): the owner's safety requirement, as one state predicate over the variables.
\* A node answers for a key only if the shard map names it, which also means
\* at most one node answers for it. While a key's copy is in flight, nobody
\* answers for the key, the copy is headed for the owner, and the sender's
\* copy has not moved on.
Safety ==
    /\ \A k \in Keys, n \in Nodes : k \in serving[n] => n = owner[k]
    /\ \A m \in net :
          m.ver > installed[m.to][m.key] =>
              /\ m.to = owner[m.key]
              /\ \A n \in Nodes : m.key \notin serving[n]
              /\ m.val = data[m.from][m.key]
\* <<< GAP g1

\* >>> GAP g2 (capstone): the owner's liveness requirement: every request is answered, and a key nobody serves is served again.
Liveness ==
    /\ \A c \in Clients : (pending[c] # None) ~> (pending[c] = None)
    /\ \A k \in Keys :
          (\A n \in Nodes : k \notin serving[n]) ~> (\E n \in Nodes : k \in serving[n])
\* <<< GAP g2

\* >>> GAP g3 (capstone): the refinement mapping: the atomic store's value for each key, read off your variables. pending and reply keep their names.
\* While a key is moving, its value is the one in the copy that has not
\* landed yet: no node holds it in a copy that anyone may read. Otherwise it
\* is the owner's copy. The spec keeps at most one such copy per key, because
\* the controller waits for each move to land before the next; Safety alone
\* does not say so (two unlanded copies from one sender with one value would
\* satisfy it). The hidden OneMoveAtATime checks it, and with one copy the
\* CHOOSE has nothing to choose between.
InFlight(k) == {m \in net : m.key = k /\ m.ver > installed[m.to][k]}

Truth(k) ==
    IF InFlight(k) = {}
    THEN data[owner[k]][k]
    ELSE (CHOOSE m \in InFlight(k) : TRUE).val

Ref == INSTANCE GateRef WITH store <- [k \in Keys |-> Truth(k)]
\* <<< GAP g3

\* Supplied: the refinement as properties a cfg can name. (Not RefSpec: the
\* grader defines that name itself when it checks your mapping.)
FollowsAtomicKV == Ref!Spec
AtomicLiveness == Ref!Liveness

\* >>> GAP g4 (capstone): the permutations your symmetry cfg uses. Argue in DECISIONS.md why they are sound.
\* Init leaves the shard map open, and no action, property or witness names a
\* particular node or key, so swapping node names (or key names) maps
\* behaviors to behaviors.
Symmetry == Permutations(Nodes) \cup Permutations(Keys)
\* <<< GAP g4
=============================================================================
