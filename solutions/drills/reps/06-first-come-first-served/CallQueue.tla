\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE CallQueue ------------------------------
(* A help line with one agent. Callers ring once each and wait on hold; the
   agent answers whoever has waited longest. `arrivals` is a history
   variable: it records the order of the calls so that a property can talk
   about it. It abstracts away hang-ups, call length and music on hold. *)
EXTENDS Naturals, Sequences, FiniteSets

CONSTANTS
    Callers \* the callers; the cfg uses {ana, ben, cai}: three can arrive in six orders

VARIABLES
    arrivals,   \* every call so far, oldest first
    hold,       \* the callers on hold, oldest first
    answered    \* the callers the agent has answered, in the order answered

vars == << arrivals, hold, answered >>

\* c has called already: c appears somewhere in arrivals.
Called(c) == \E i \in 1..Len(arrivals) : arrivals[i] = c

TypeOK ==
    /\ arrivals \in Seq(Callers)
    /\ hold \in Seq(Callers)
    /\ answered \in Seq(Callers)

Init ==
    /\ arrivals = << >>
    /\ hold = << >>
    /\ answered = << >>

Ring(c) ==
    /\ ~Called(c)
    /\ arrivals' = Append(arrivals, c)
    /\ hold' = Append(hold, c)
    /\ UNCHANGED answered

\* >>> GAP g1 (core): the agent answers the caller who has waited longest.
Answer ==
    /\ hold # << >>
    /\ answered' = Append(answered, Head(hold))
    /\ hold' = Tail(hold)
    /\ UNCHANGED arrivals
\* <<< GAP g1

Next ==
    \/ \E c \in Callers : Ring(c)
    \/ Answer

Spec == Init /\ [][Next]_vars

\* First come, first served: the answered callers, then the ones on hold,
\* are exactly the callers in the order they rang. \o is read "followed by".
FirstComeFirstServed == answered \o hold = arrivals

\* Witness: everyone has been answered.
AllAnswered == Len(answered) = Cardinality(Callers)
=============================================================================
