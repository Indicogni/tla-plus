\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE Rollout --------------------------------
(* The intent of a feature-flag service: the operator publishes flag values
   one after another, and the app may run with any value that was ever
   published, however old. To say that, the spec keeps every published value
   in published. It abstracts away caches, refresh timers and the network. *)

CONSTANTS
    Values, \* the flag values; the cfg uses two model values, so an old
            \* value can be overwritten and forgotten by a cache
    Unset   \* a model value: the flag before anything is published

ASSUME Unset \notin Values

VARIABLES
    flag,       \* the value most recently published
    published,  \* every value ever published, Unset included
    active      \* the value the app is running with

vars == << flag, published, active >>

TypeOK ==
    /\ flag \in Values \cup {Unset}
    /\ published \in SUBSET (Values \cup {Unset})
    /\ active \in Values \cup {Unset}

Init ==
    /\ flag = Unset
    /\ published = {Unset}
    /\ active = Unset

Publish(v) ==
    /\ flag' = v
    /\ published' = published \cup {v}
    /\ UNCHANGED active

\* The app switches to some value that was published at some point.
Adopt ==
    /\ active' \in published
    /\ UNCHANGED << flag, published >>

Next ==
    \/ \E v \in Values : Publish(v)
    \/ Adopt

Spec == Init /\ [][Next]_vars

\* Witness: both values have been published.
BothPublished == Values \subseteq published
=============================================================================
