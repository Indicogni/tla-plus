\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE Microphone ------------------------------
(* A panel discussion with one microphone. A speaker raises a hand, takes the
   microphone when it is free, speaks, and hands it back. It abstracts away
   the moderator, what is said and how long anyone talks. *)
EXTENDS Naturals

CONSTANTS
    S1, S2  \* two speakers; the cfg makes them model values. Two are enough
            \* for one to keep the microphone away from the other.

Speakers == {S1, S2}

VARIABLES
    hand,   \* hand[s] is "down", "raised" or "speaking"
    mic     \* "free" or "taken"

vars == << hand, mic >>

TypeOK ==
    /\ hand \in [Speakers -> {"down", "raised", "speaking"}]
    /\ mic \in {"free", "taken"}

Init ==
    /\ hand = [s \in Speakers |-> "down"]
    /\ mic = "free"

\* Nobody has to want to speak.
RaiseHand(s) ==
    /\ hand[s] = "down"
    /\ hand' = [hand EXCEPT ![s] = "raised"]
    /\ UNCHANGED mic

TakeMic(s) ==
    /\ hand[s] = "raised"
    /\ mic = "free"
    /\ hand' = [hand EXCEPT ![s] = "speaking"]
    /\ mic' = "taken"

HandBack(s) ==
    /\ hand[s] = "speaking"
    /\ hand' = [hand EXCEPT ![s] = "down"]
    /\ mic' = "free"

Next ==
    \/ \E s \in Speakers : RaiseHand(s)
    \/ \E s \in Speakers : TakeMic(s)
    \/ \E s \in Speakers : HandBack(s)

Spec == Init /\ [][Next]_vars

\* >>> GAP g1 (warm-up): this fairness lets one speaker keep the microphone from the other. Change the one conjunct that needs more.
LiveSpec ==
    /\ Spec
    /\ \A s \in Speakers : WF_vars(TakeMic(s))  \* GAP
    /\ \A s \in Speakers : WF_vars(HandBack(s))
\* <<< GAP g1

\* Liveness: every speaker who raises a hand eventually speaks.
EveryoneSpeaks == \A s \in Speakers : (hand[s] = "raised") ~> (hand[s] = "speaking")

\* Witness: one speaker talks while the other waits with a hand up.
OneWaits == \E s, t \in Speakers : hand[s] = "speaking" /\ hand[t] = "raised"
=============================================================================
