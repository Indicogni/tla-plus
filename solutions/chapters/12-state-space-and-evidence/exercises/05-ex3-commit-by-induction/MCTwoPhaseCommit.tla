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
IndInv ==
    /\ Consistent
    \* A decision message is sent exactly when the coordinator has decided.
    /\ (CommitMsg \in sent) = (coord = "committed")
    /\ (AbortMsg \in sent) = (coord = "aborted")
    \* A commit needs every yes vote.
    /\ CommitMsg \in sent => \A p \in Participants : YesMsg(p) \in sent
    \* Each participant's state is explained by a message.
    /\ \A p \in Participants : part[p] = "committed" => CommitMsg \in sent
    /\ \A p \in Participants : part[p] = "ready" => YesMsg(p) \in sent
    \* A yes vote comes from a participant that has voted, and a voter
    \* aborts only when told to.
    /\ \A p \in Participants : YesMsg(p) \in sent => part[p] # "working"
    /\ \A p \in Participants :
          (YesMsg(p) \in sent /\ part[p] = "aborted") => AbortMsg \in sent
\* <<< GAP g1

\* Every typed state in which IndInv holds, reachable or not.
IndInit == TypeOK /\ IndInv

\* Witness for your cfg: a finished, committed transaction among the
\* starting states. Only a check that starts from IndInit reaches it at
\* the first level; a check from Init needs many steps to get there.
StartsCommitted == AllCommitted /\ TLCGet("level") = 1
=============================================================================
