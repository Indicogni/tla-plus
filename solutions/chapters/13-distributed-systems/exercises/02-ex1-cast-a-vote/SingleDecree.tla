\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE SingleDecree ----------------------------
(* A group of acceptors agrees on one value, in numbered ballots. A ballot's
   leader may propose only after a quorum of acceptors has promised to
   ignore older ballots, and it must propose the value of the newest vote
   that quorum reports. A value is chosen once a quorum has voted for it in
   one ballot. It abstracts away messages (a leader reads its quorum's state
   in one step), how leaders are picked, and learning the outcome. A crashed
   acceptor is one that takes no more steps, so crashes need no action. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Acceptors,  \* the cfgs use {a1, a2, a3}: three acceptors are the fewest
                \* where a quorum (any two) can lose one member and still exist
    Values,     \* the cfgs use {v1, v2}: two values are enough to disagree
    MaxBallot   \* the cfgs use 2: a second ballot is where a new leader can
                \* contradict a value the first ballot already chose

Ballots == 1..MaxBallot
None == "none"

\* A quorum is a strict majority. Any two majorities share an acceptor.
Quorums == {Q \in SUBSET Acceptors : 2 * Cardinality(Q) > Cardinality(Acceptors)}

VARIABLES
    promised,   \* promised[a]: the highest ballot a has joined; 0 for none
    votes,      \* every vote cast: records [acc, bal, val]
    proposal    \* proposal[b]: the value ballot b's leader proposed, or None

vars == << promised, votes, proposal >>

Vote == [acc : Acceptors, bal : Ballots, val : Values]

TypeOK ==
    /\ promised \in [Acceptors -> 0..MaxBallot]
    /\ votes \subseteq Vote
    /\ proposal \in [Ballots -> Values \cup {None}]

Init ==
    /\ promised = [a \in Acceptors |-> 0]
    /\ votes = {}
    /\ proposal = [b \in Ballots |-> None]

\* Acceptor a joins ballot b, promising never to vote in an older ballot.
Promise(a, b) ==
    /\ promised[a] < b
    /\ promised' = [promised EXCEPT ![a] = b]
    /\ UNCHANGED << votes, proposal >>

\* v is safe to propose in ballot b, judged from quorum Q: either nobody in
\* Q voted before b, or v is the value of the newest such vote.
SafeIn(v, b, Q) ==
    LET prior == {vt \in votes : vt.acc \in Q /\ vt.bal < b}
    IN  \/ prior = {}
        \/ \E vt \in prior :
              /\ vt.val = v
              /\ \A other \in prior : other.bal <= vt.bal

\* Ballot b's leader proposes v, once a quorum has joined b, and only a
\* value that quorum's votes make safe. One proposal per ballot.
Propose(b, v) ==
    /\ proposal[b] = None
    /\ \E Q \in Quorums :
          /\ \A a \in Q : promised[a] >= b
          /\ SafeIn(v, b, Q)
    /\ proposal' = [proposal EXCEPT ![b] = v]
    /\ UNCHANGED << promised, votes >>

\* >>> GAP g1 (warm-up): acceptor a votes for ballot b's proposal: only once there is one, never in a ballot older than one it promised, and voting in b counts as joining b.
Accept(a, b) ==
    /\ proposal[b] # None
    /\ promised[a] <= b
    /\ \A vt \in votes : ~(vt.acc = a /\ vt.bal = b)
    /\ votes' = votes \cup {[acc |-> a, bal |-> b, val |-> proposal[b]]}
    /\ promised' = [promised EXCEPT ![a] = b]
    /\ UNCHANGED proposal
\* <<< GAP g1

Next ==
    \/ \E a \in Acceptors, b \in Ballots : Promise(a, b)
    \/ \E b \in Ballots, v \in Values : Propose(b, v)
    \/ \E a \in Acceptors, b \in Ballots : Accept(a, b)

Spec == Init /\ [][Next]_vars

----------------------------------------------------------------------------
ChosenIn(v, b) == \E Q \in Quorums : \A a \in Q : [acc |-> a, bal |-> b, val |-> v] \in votes
Chosen == {v \in Values : \E b \in Ballots : ChosenIn(v, b)}

\* Safety: at most one value is ever chosen.
Agreement == \A v, w \in Chosen : v = w

\* Witness: one value chosen in both ballots. Ballot 2's promise quorum
\* always includes a ballot 1 voter, so the leader of ballot 2 had to act on
\* an earlier vote. Reaching it shows that case was searched, not that the
\* adoption rule is needed: NaiveDecree can reach it by luck.
ChosenTwice == \E v \in Values : ChosenIn(v, 1) /\ ChosenIn(v, 2)

\* The course's check of your Accept (SingleDecree.grader.cfg): every vote is
\* for its ballot's proposal, and an acceptor that voted in a ballot has
\* joined it.
VotesFollowProposals ==
    \A vt \in votes : proposal[vt.bal] = vt.val /\ promised[vt.acc] >= vt.bal
=============================================================================
