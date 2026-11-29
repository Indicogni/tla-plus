\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE MCRecoverVariants -------------------------
(* Evidence for EXPLAIN.md: two other Recover actions, each run by its own
   cfg. RecoverReset starts over with coord back at "collecting", the
   tempting mistake. RecoverPresumedAbort aborts whatever was undecided. *)
EXTENDS CoordinatorRecovery

RecoverReset ==
    /\ ~up
    /\ up' = TRUE
    /\ coord' = "collecting"
    /\ UNCHANGED << part, yes, crashed, net >>

RecoverPresumedAbort ==
    /\ ~up
    /\ up' = TRUE
    /\ IF coord = "collecting"
          THEN /\ coord' = "aborted"
               /\ net' = net \cup {[kind |-> "abort"]}
          ELSE UNCHANGED << coord, net >>
    /\ UNCHANGED << part, yes, crashed >>

\* Next, with recovery R in place of Recover.
NextWith(R) ==
    \/ \E p \in Participants : VoteYes(p)
    \/ \E p \in Participants : Refuse(p)
    \/ \E p \in Participants : Tally(p)
    \/ Commit
    \/ Abort
    \/ \E p \in Participants : LearnCommit(p)
    \/ \E p \in Participants : LearnAbort(p)
    \/ Crash
    \/ R
    \/ Finished

ResetSpec == Init /\ [][NextWith(RecoverReset)]_vars

PresumedAbortSpec ==
    /\ Init /\ [][NextWith(RecoverPresumedAbort)]_vars
    /\ WF_vars(RecoverPresumedAbort)
    /\ \A p \in Participants : WF_vars(VoteYes(p) \/ Refuse(p))
    /\ \A p \in Participants : WF_vars(Tally(p))
    /\ WF_vars(Commit)
    /\ WF_vars(Abort)
    /\ \A p \in Participants : WF_vars(LearnCommit(p))
    /\ \A p \in Participants : WF_vars(LearnAbort(p))
=============================================================================
