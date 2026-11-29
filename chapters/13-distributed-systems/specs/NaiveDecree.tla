\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE NaiveDecree -----------------------------
(* SingleDecree with one rule missing, marked below: a ballot's leader waits
   for a quorum's promises, then proposes any value it likes, without
   asking what that quorum voted for before. A value is chosen once a
   quorum has voted for it in one ballot. It abstracts away messages (a
   leader reads its quorum's state in one step), how leaders are picked, and
   learning the outcome. A crashed acceptor is one that takes no more steps,
   so crashes need no action. *)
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

\* THE CHANGE: the leader still waits for a quorum to join ballot b, but it
\* no longer checks SafeIn. "The quorum promised, so the ballot is mine."
Propose(b, v) ==
    /\ proposal[b] = None
    /\ \E Q \in Quorums :
          /\ \A a \in Q : promised[a] >= b
    /\ proposal' = [proposal EXCEPT ![b] = v]
    /\ UNCHANGED << promised, votes >>

\* Acceptor a votes for ballot b's proposal, unless it promised a newer ballot.
Accept(a, b) ==
    /\ proposal[b] # None
    /\ promised[a] <= b
    /\ \A vt \in votes : ~(vt.acc = a /\ vt.bal = b)
    /\ votes' = votes \cup {[acc |-> a, bal |-> b, val |-> proposal[b]]}
    /\ promised' = [promised EXCEPT ![a] = b]
    /\ UNCHANGED proposal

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

=============================================================================
