\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCRaftLite -----------------------------
(* The course's broken clusters for checking your LeaderCompleteness.
   In the first two, a voter no longer asks whether the candidate's log is
   up to date. In StaleSpec everything else is RaftLite. In QuietSpec only
   the first term's leader ever commits, so no two committed entries can
   clash: StateMachineSafety holds there, and LeaderCompleteness must still
   fail. The other five each break the claim in a way an almost-right
   LeaderCompleteness misses. In LengthSpec voters compare only lengths, and
   in LastTermSpec only last terms: each keeps one half of UpToDate. In
   SkipSpec votes are stale and elections win only terms 1 and 3, so the
   leader that lacks an entry is in a term that is neither 2 nor MaxTerm.
   In OverwriteSpec elections are RaftLite's, but a leader may replace an
   older term's entry in its own log with one of its own term: the newest
   leader's log is long enough and its entries new enough, and it holds the
   wrong entry. In ShortSpec votes are stale and only the first term's
   leader appends, so no log holds a wrong entry: a later leader only lacks
   entries at the end of its log.
   Leave this file as it is. *)
EXTENDS RaftLite

StaleElect(s, Q, t) ==
    /\ s \in Q
    /\ \A v \in Q : term[v] < t
    /\ term' = [v \in Servers |-> IF v \in Q THEN t ELSE term[v]]
    /\ role' = [v \in Servers |-> IF v = s THEN "leader"
                                  ELSE IF v \in Q THEN "follower" ELSE role[v]]
    /\ UNCHANGED << log, committed >>

StaleNext ==
    \/ \E s \in Servers, Q \in Quorums, t \in 1..MaxTerm : StaleElect(s, Q, t)
    \/ \E l \in Servers : ClientRequest(l)
    \/ \E l, f \in Servers : Replicate(l, f)
    \/ \E l \in Servers, i \in 1..MaxLog : Commit(l, i)

QuietNext ==
    \/ \E s \in Servers, Q \in Quorums, t \in 1..MaxTerm : StaleElect(s, Q, t)
    \/ \E l \in Servers : ClientRequest(l)
    \/ \E l, f \in Servers : Replicate(l, f)
    \/ \E l \in Servers, i \in 1..MaxLog : term[l] = 1 /\ Commit(l, i)

\* Voters ask only that the candidate's log is at least as long as theirs.
LengthElect(s, Q, t) ==
    /\ s \in Q
    /\ \A v \in Q : term[v] < t /\ Len(log[s]) >= Len(log[v])
    /\ term' = [v \in Servers |-> IF v \in Q THEN t ELSE term[v]]
    /\ role' = [v \in Servers |-> IF v = s THEN "leader"
                                  ELSE IF v \in Q THEN "follower" ELSE role[v]]
    /\ UNCHANGED << log, committed >>

\* Voters ask only that the candidate's last entry is at least as new.
LastTermElect(s, Q, t) ==
    /\ s \in Q
    /\ \A v \in Q : term[v] < t /\ LastTerm(log[s]) >= LastTerm(log[v])
    /\ term' = [v \in Servers |-> IF v \in Q THEN t ELSE term[v]]
    /\ role' = [v \in Servers |-> IF v = s THEN "leader"
                                  ELSE IF v \in Q THEN "follower" ELSE role[v]]
    /\ UNCHANGED << log, committed >>

\* Everything but elections, as in RaftLite.
Work ==
    \/ \E l \in Servers : ClientRequest(l)
    \/ \E l, f \in Servers : Replicate(l, f)
    \/ \E l \in Servers, i \in 1..MaxLog : Commit(l, i)

LengthNext ==
    \/ \E s \in Servers, Q \in Quorums, t \in 1..MaxTerm : LengthElect(s, Q, t)
    \/ Work

LastTermNext ==
    \/ \E s \in Servers, Q \in Quorums, t \in 1..MaxTerm : LastTermElect(s, Q, t)
    \/ Work

SkipNext ==
    \/ \E s \in Servers, Q \in Quorums, t \in {1, 3} : StaleElect(s, Q, t)
    \/ Work

\* Raft's leaders never change their own log. Here leader l replaces an
\* entry of an older term, at index i, with a new entry of its own term.
Overwrite(l, i) ==
    /\ role[l] = "leader"
    /\ i \in 1..Len(log[l])
    /\ log[l][i] < term[l]
    /\ log' = [log EXCEPT ![l] = [log[l] EXCEPT ![i] = term[l]]]
    /\ UNCHANGED << term, role, committed >>

OverwriteNext ==
    \/ \E s \in Servers, Q \in Quorums, t \in 1..MaxTerm : Elect(s, Q, t)
    \/ Work
    \/ \E l \in Servers, i \in 1..MaxLog : Overwrite(l, i)

ShortNext ==
    \/ \E s \in Servers, Q \in Quorums, t \in 1..MaxTerm : StaleElect(s, Q, t)
    \/ \E l \in Servers : term[l] = 1 /\ ClientRequest(l)
    \/ \E l, f \in Servers : Replicate(l, f)
    \/ \E l \in Servers, i \in 1..MaxLog : Commit(l, i)

StaleSpec == Init /\ [][StaleNext]_vars
QuietSpec == Init /\ [][QuietNext]_vars
LengthSpec == Init /\ [][LengthNext]_vars
LastTermSpec == Init /\ [][LastTermNext]_vars
SkipSpec == Init /\ [][SkipNext]_vars
OverwriteSpec == Init /\ [][OverwriteNext]_vars
ShortSpec == Init /\ [][ShortNext]_vars

\* Witness: something is committed and a second-term leader exists, the
\* moment your claim is about.
CommittedThenSecondLeader ==
    /\ committed # {}
    /\ \E s \in Servers : role[s] = "leader" /\ term[s] = 2

\* Witness: something is committed and a leader of a later term exists.
CommittedThenLaterLeader ==
    /\ committed # {}
    /\ \E s \in Servers : role[s] = "leader" /\ term[s] > 1
=============================================================================
