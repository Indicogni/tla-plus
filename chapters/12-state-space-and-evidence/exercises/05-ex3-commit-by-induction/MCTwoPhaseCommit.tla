\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCTwoPhaseCommit ---------------------------
(* An inductive invariant for TwoPhaseCommit, and the start of its
   induction check. Consistent holds in every reachable state; it is not
   inductive on its own. *)
EXTENDS TwoPhaseCommit, TLC

\* Names for the messages, to keep the invariant readable.
YesMsg(p) == [kind |-> "yes", from |-> p]
CommitMsg == [kind |-> "commit"]
AbortMsg == [kind |-> "abort"]

\* >>> GAP g1 (stretch): an inductive invariant that implies Consistent. Relate each variable to the messages that explain it.
IndInv == TRUE                               \* GAP
\* <<< GAP g1

\* Every typed state in which IndInv holds, reachable or not.
IndInit == TypeOK /\ IndInv

\* Witness for your cfg: a finished, committed transaction among the
\* starting states. Only a check that starts from IndInit reaches it at
\* the first level; a check from Init needs many steps to get there.
StartsCommitted == AllCommitted /\ TLCGet("level") = 1
=============================================================================
