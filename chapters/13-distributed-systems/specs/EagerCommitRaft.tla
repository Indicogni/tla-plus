\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE EagerCommitRaft ---------------------------
(* RaftLite with one condition missing, marked below: a leader may commit
   an entry from an older term by counting the servers that hold it. A
   teammate removed the condition because "a majority holds it, so it is
   safe". Every other line is RaftLite's. 13-05 checks it with RaftLite's
   bounds; the stretch 13-05-ex3 asks what those bounds can show. *)
EXTENDS Naturals, Sequences, FiniteSets

CONSTANTS
    Servers,    \* the cfg uses {s1, s2, s3}, as RaftLite.cfg does: a majority can lose a member
    MaxTerm,    \* the cfg uses 2, as RaftLite.cfg does: whether that is big
                \* enough for this change is the question 13-05 asks
    MaxLog      \* the cfg uses 2, as RaftLite.cfg does

Quorums == {Q \in SUBSET Servers : 2 * Cardinality(Q) > Cardinality(Servers)}

Min(a, b) == IF a < b THEN a ELSE b

LastTerm(l) == IF l = << >> THEN 0 ELSE l[Len(l)]

\* Log a is at least as up to date as log b: a newer last entry, or the same
\* last term and at least as long.
UpToDate(a, b) ==
    \/ LastTerm(a) > LastTerm(b)
    \/ LastTerm(a) = LastTerm(b) /\ Len(a) >= Len(b)

\* How many entries two logs share from the start.
Common(a, b) ==
    CHOOSE n \in 0..Min(Len(a), Len(b)) :
        /\ \A k \in 1..n : a[k] = b[k]
        /\ (n = Min(Len(a), Len(b)) \/ a[n + 1] # b[n + 1])

VARIABLES
    term,       \* term[s]: the newest term s has seen
    role,       \* role[s]: "follower" or "leader"
    log,        \* log[s]: a sequence of entries; an entry is the term that made it
    committed   \* every entry some leader has marked committed: pairs << index, term >>

vars == << term, role, log, committed >>

TypeOK ==
    /\ term \in [Servers -> 0..MaxTerm]
    /\ role \in [Servers -> {"follower", "leader"}]
    /\ log \in [Servers -> Seq(1..MaxTerm)]
    /\ \A s \in Servers : Len(log[s]) <= MaxLog
    /\ committed \subseteq (1..MaxLog) \X (1..MaxTerm)

Init ==
    /\ term = [s \in Servers |-> 0]
    /\ role = [s \in Servers |-> "follower"]
    /\ log = [s \in Servers |-> << >>]
    /\ committed = {}

\* s wins term t with the votes of quorum Q, in one step. A candidate that
\* times out again and again skips terms, so t is any term newer than every
\* voter's: nobody votes twice in t. And s's log must be at least as up to
\* date as each voter's.
Elect(s, Q, t) ==
    /\ s \in Q
    /\ \A v \in Q : term[v] < t /\ UpToDate(log[s], log[v])
    /\ term' = [v \in Servers |-> IF v \in Q THEN t ELSE term[v]]
    /\ role' = [v \in Servers |-> IF v = s THEN "leader"
                                  ELSE IF v \in Q THEN "follower" ELSE role[v]]
    /\ UNCHANGED << log, committed >>

\* A client asks leader l to log a command: l appends an entry of its term.
ClientRequest(l) ==
    /\ role[l] = "leader"
    /\ Len(log[l]) < MaxLog
    /\ log' = [log EXCEPT ![l] = Append(log[l], term[l])]
    /\ UNCHANGED << term, role, committed >>

\* Leader l sends follower f the first entry they disagree on. f keeps what
\* they share, drops whatever conflicts after it, appends l's entry, and
\* moves into l's term.
Replicate(l, f) ==
    /\ role[l] = "leader"
    /\ f # l
    /\ term[f] <= term[l]
    /\ LET n == Common(log[l], log[f])
       IN  /\ n < Len(log[l])
           /\ log' = [log EXCEPT ![f] = Append(SubSeq(log[f], 1, n), log[l][n + 1])]
    /\ term' = [term EXCEPT ![f] = term[l]]
    /\ role' = [role EXCEPT ![f] = "follower"]
    /\ UNCHANGED committed

\* Leader l marks its first i entries committed, once a quorum in l's term
\* holds entry i. THE CHANGE: entry i no longer has to be from l's term.
Commit(l, i) ==
    /\ role[l] = "leader"
    /\ i \in 1..Len(log[l])
    /\ \E Q \in Quorums :
          \A f \in Q : /\ term[f] = term[l]
                       /\ Len(log[f]) >= i
                       /\ log[f][i] = log[l][i]
    /\ committed' = committed \cup {<< k, log[l][k] >> : k \in 1..i}
    /\ UNCHANGED << term, role, log >>

Next ==
    \/ \E s \in Servers, Q \in Quorums, t \in 1..MaxTerm : Elect(s, Q, t)
    \/ \E l \in Servers : ClientRequest(l)
    \/ \E l, f \in Servers : Replicate(l, f)
    \/ \E l \in Servers, i \in 1..MaxLog : Commit(l, i)

Spec == Init /\ [][Next]_vars

----------------------------------------------------------------------------
\* If two logs hold the same term at the same index, they agree on every
\* entry up to that index.
LogMatching ==
    \A s, r \in Servers :
        \A i \in 1..Min(Len(log[s]), Len(log[r])) :
            log[s][i] = log[r][i] => SubSeq(log[s], 1, i) = SubSeq(log[r], 1, i)

\* Never two different entries committed at the same index.
StateMachineSafety ==
    \A x, y \in committed : x[1] = y[1] => x[2] = y[2]

\* Witness: an entry of the first term and an entry of the second term are
\* both committed, as in RaftLite.
CommittedAcrossTerms ==
    /\ << 1, 1 >> \in committed
    /\ \E i \in 1..MaxLog : << i, 2 >> \in committed
=============================================================================
