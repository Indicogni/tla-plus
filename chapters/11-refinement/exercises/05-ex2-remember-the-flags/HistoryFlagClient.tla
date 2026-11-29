\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE HistoryFlagClient ---------------------------
(* FlagClient with a history variable, so that it can be checked against
   Rollout. The history variable remembers; it must never change what
   FlagClient does. *)
EXTENDS FlagClient

VARIABLE everPublished  \* every value ever published, Unset included

\* >>> GAP g1 (core): what the history holds before anything is published.
HInit ==
    /\ Init
    /\ everPublished = {}                    \* GAP
\* <<< GAP g1

\* >>> GAP g2 (core): a publish, and what it adds to the history.
HPublish(v) ==
    /\ Publish(v)
    /\ UNCHANGED everPublished               \* GAP
\* <<< GAP g2

HRefresh ==
    /\ Refresh
    /\ UNCHANGED everPublished

HAdopt ==
    /\ Adopt
    /\ UNCHANGED everPublished

HNext ==
    \/ \E v \in Values : HPublish(v)
    \/ HRefresh
    \/ HAdopt

HSpec == HInit /\ [][HNext]_<< vars, everPublished >>

\* >>> GAP g3 (core): the mapping. Rollout's flag is the server's value; what is its published?
R == INSTANCE Rollout WITH flag <- server, published <- {server, cache, active}  \* GAP
\* <<< GAP g3

RInit == R!Init
RStep == [][R!Next]_R!vars

\* Witness on the shadow: both values are in the abstract published set.
ShadowBothPublished == R!BothPublished
=============================================================================
