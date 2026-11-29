\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE TaskBoard -------------------------------
(* The task board from earlier chapters, cut down to one open task. Workers
   send claims for it over a network that can lose them. The board gives the
   task to the first claim it receives. A worker whose claim got no answer
   sends it again: its timeout fired. It abstracts away the timeout's length,
   replies, duplicates and every task but one. *)
EXTENDS Naturals

CONSTANTS
    W1, W2, \* two workers; the cfg makes them model values. Two are enough
            \* for the board to choose between claims.
    NoOne   \* a model value: owner = NoOne while the task is unclaimed

Workers == {W1, W2}

VARIABLES
    ask,    \* ask[w] is "idle" or "asking"
    net,    \* the workers whose claim is in flight
    owner   \* the worker who got the task, or NoOne

vars == << ask, net, owner >>

TypeOK ==
    /\ ask \in [Workers -> {"idle", "asking"}]
    /\ net \subseteq Workers
    /\ owner \in Workers \cup {NoOne}

Init ==
    /\ ask = [w \in Workers |-> "idle"]
    /\ net = {}
    /\ owner = NoOne

\* A worker decides to claim the open task and sends its claim.
Request(w) ==
    /\ ask[w] = "idle"
    /\ owner = NoOne
    /\ ask' = [ask EXCEPT ![w] = "asking"]
    /\ net' = net \cup {w}
    /\ UNCHANGED owner

\* The board receives a claim. The first one wins.
Receive(w) ==
    /\ w \in net
    /\ net' = net \ {w}
    /\ owner' = IF owner = NoOne THEN w ELSE owner
    /\ UNCHANGED ask

\* The network drops a claim. Loss is an action now, not an absence.
Lose(w) ==
    /\ w \in net
    /\ net' = net \ {w}
    /\ UNCHANGED << ask, owner >>

\* The worker's timeout fires with no answer and the task still open: it sends
\* the claim again.
Retry(w) ==
    /\ ask[w] = "asking"
    /\ w \notin net
    /\ owner = NoOne
    /\ net' = net \cup {w}
    /\ UNCHANGED << ask, owner >>

Next ==
    \/ \E w \in Workers : Request(w)
    \/ \E w \in Workers : Receive(w)
    \/ \E w \in Workers : Lose(w)
    \/ \E w \in Workers : Retry(w)

Spec == Init /\ [][Next]_vars

\* Weak fairness on receiving and on retrying. No fairness on Lose (the
\* network need not lose anything) or on Request (nobody has to ask).
WFSpec ==
    /\ Spec
    /\ \A w \in Workers : WF_vars(Receive(w))
    /\ \A w \in Workers : WF_vars(Retry(w))

\* A claim that is sent again and again is eventually received: strong
\* fairness on Receive. Retrying stays weakly fair: the timer keeps firing.
LiveSpec ==
    /\ Spec
    /\ \A w \in Workers : SF_vars(Receive(w))
    /\ \A w \in Workers : WF_vars(Retry(w))

\* Safety: once the task has an owner, it keeps that owner.
OwnerStays == [][owner # NoOne => owner' = owner]_vars

\* Liveness: once anyone asks, the task eventually has an owner.
EventuallyClaimed == (\E w \in Workers : ask[w] = "asking") ~> (owner # NoOne)

\* Witness: a claim was lost and the task is still open, so the worker must
\* retry. Reaching it needs a request and a loss.
LostAndOpen == \E w \in Workers : ask[w] = "asking" /\ w \notin net /\ owner = NoOne
=============================================================================
