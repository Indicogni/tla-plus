\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE PrimaryHandoff ----------------------------
(* Three database replicas, exactly one of which starts as the primary. A
   backup may put itself forward as a candidate, and may withdraw. The
   primary hands its role to a candidate by stepping down, pointing the
   directory at the candidate, and sending it a handoff message; the
   candidate becomes primary when the message arrives. A counter records
   how many role changes have happened, for the operations dashboard.
   Nothing in the protocol reads it. It abstracts away crashes, elections,
   message loss and the data being replicated. *)
EXTENDS Naturals, TLC

CONSTANTS
    Replicas    \* the replicas, as model values; the grader uses three

VARIABLES
    role,       \* role[r]: "backup", "candidate" or "primary"
    directory,  \* the replica clients are told to send writes to
    net,        \* the handoff messages in flight
    changes     \* how many steps have happened so far; it only ever grows

vars == << role, directory, net, changes >>

HandoffMsg(r) == [type |-> "handoff", to |-> r]

Messages == {HandoffMsg(r) : r \in Replicas}

TypeOK ==
    /\ role \in [Replicas -> {"backup", "candidate", "primary"}]
    /\ directory \in Replicas
    /\ net \subseteq Messages
    /\ changes \in Nat

Init ==
    /\ \E r \in Replicas :
          /\ role = [s \in Replicas |-> IF s = r THEN "primary" ELSE "backup"]
          /\ directory = r
    /\ net = {}
    /\ changes = 0

Nominate(r) ==
    /\ role[r] = "backup"
    /\ role' = [role EXCEPT ![r] = "candidate"]
    /\ changes' = changes + 1
    /\ UNCHANGED << directory, net >>

Withdraw(r) ==
    /\ role[r] = "candidate"
    /\ role' = [role EXCEPT ![r] = "backup"]
    /\ changes' = changes + 1
    /\ UNCHANGED << directory, net >>

HandOff(r, c) ==
    /\ role[r] = "primary"
    /\ role[c] = "candidate"
    /\ role' = [role EXCEPT ![r] = "backup"]
    /\ directory' = c
    /\ net' = net \cup {HandoffMsg(c)}
    /\ changes' = changes + 1

TakeOver(c) ==
    /\ HandoffMsg(c) \in net
    /\ role' = [role EXCEPT ![c] = "primary"]
    /\ net' = net \ {HandoffMsg(c)}
    /\ changes' = changes + 1
    /\ UNCHANGED directory

Next ==
    \/ \E r \in Replicas : Nominate(r)
    \/ \E r \in Replicas : Withdraw(r)
    \/ \E r, c \in Replicas : HandOff(r, c)
    \/ \E c \in Replicas : TakeOver(c)

Spec == Init /\ [][Next]_vars

\* The operator's requirement: at most one replica is primary.
OnePrimary ==
    \A r, s \in Replicas : (role[r] = "primary" /\ role[s] = "primary") => r = s

\* The teammate's quick fix, used by the starter cfg: stop exploring after
\* one change.
QuickCap == changes <= 1

\* The witness your cfg must reach: a handoff on its way while another
\* replica is still a candidate.
HandoffWithRival ==
    \E c \in Replicas : /\ HandoffMsg(c) \in net
                        /\ \E s \in Replicas \ {c} : role[s] = "candidate"

\* The second witness your cfg must reach: a handoff is still on its way to
\* a replica that has withdrawn, while every other replica is a candidate.
\* A check that stops the search early, or that merges states with
\* different messages in flight, does not get here.
\* @lesson 12-02
HandoffToWithdrawn ==
    \E c \in Replicas : /\ HandoffMsg(c) \in net
                        /\ role[c] = "backup"
                        /\ \A s \in Replicas \ {c} : role[s] = "candidate"

\* The grader's state budget, checked by your cfg as an invariant. It is the
\* number of distinct states of the protocol once the counter and the names
\* of the replicas stop mattering. A check without a symmetry set keeps the
\* names and does not fit. A cap keeps the counter; the witnesses and the
\* coverage check, not this budget, catch a cap that cuts the search.
\* @lesson 12-03
WithinBudget == TLCGet("distinct") <= 9

\* >>> GAP g1 (twin): define the operators your cfg needs for sound reductions: a view and a symmetry set.
\* Two states that agree on everything but the counter have the same future,
\* because no action reads the counter. The only property that mentions it,
\* TypeOK's changes \in Nat, holds in every state.
RoleView == << role, directory, net >>

\* No action or property names a particular replica, and the initial states
\* are closed under swapping replicas, so swapping two replicas maps every
\* reachable state to a reachable state with the same future.
ReplicaSymmetry == Permutations(Replicas)
\* <<< GAP g1
=============================================================================
