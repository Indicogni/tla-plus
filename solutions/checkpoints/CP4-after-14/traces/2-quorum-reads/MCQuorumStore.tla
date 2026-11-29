\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCQuorumStore ----------------------------
(* A check on the answer to trace task 2, not a lesson model. The answer
   says that in every shortest violating trace exactly WriteQuorum replicas
   hold the new version when the read returns the old one, so the read asked
   the others; and it compares quorum sizes. *)
EXTENDS QuorumStore, TLC

\* In every violating state TLC can reach within five states (four steps),
\* exactly WriteQuorum replicas hold the new version.
ShortestShape ==
    (TLCGet("level") <= 5 /\ ~ReadsLatest)
        => Cardinality({r \in Replicas : version[r] = "new"}) = WriteQuorum

\* Witness: a read has run, which needs a write to succeed first.
ReadDone == result # "none"

\* Witness for ShortestShape: a violating state within five states, so its
\* pass is not vacuous.
ShortViolation == TLCGet("level") <= 5 /\ ~ReadsLatest
=============================================================================
