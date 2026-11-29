\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE FlagClient ------------------------------
(* A feature-flag server and one app with a local cache. The operator
   publishes to the server, the app refreshes its cache from the server now
   and then, and adopts whatever its cache holds. Only current values are
   kept: a value overwritten on the server and in the cache is gone. It
   abstracts away timers, the network and other apps. *)

CONSTANTS
    Values, \* the flag values; the cfg uses two model values
    Unset   \* a model value: the flag before anything is published

ASSUME Unset \notin Values

VARIABLES
    server, \* the value on the server
    cache,  \* the app's cached copy
    active  \* the value the app is running with

vars == << server, cache, active >>

TypeOK ==
    /\ server \in Values \cup {Unset}
    /\ cache \in Values \cup {Unset}
    /\ active \in Values \cup {Unset}

Init ==
    /\ server = Unset
    /\ cache = Unset
    /\ active = Unset

Publish(v) ==
    /\ server' = v
    /\ UNCHANGED << cache, active >>

Refresh ==
    /\ cache # server
    /\ cache' = server
    /\ UNCHANGED << server, active >>

Adopt ==
    /\ active # cache
    /\ active' = cache
    /\ UNCHANGED << server, cache >>

Next ==
    \/ \E v \in Values : Publish(v)
    \/ Refresh
    \/ Adopt

Spec == Init /\ [][Next]_vars

\* Witness: the app runs with a value the server has already replaced.
RunningOld == active # Unset /\ active # server
=============================================================================
