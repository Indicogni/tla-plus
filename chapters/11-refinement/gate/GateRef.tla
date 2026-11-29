\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE GateRef --------------------------------
(* The atomic register that gate 11's cache must implement. A processor asks
   to store a value, and the store happens all at once, in one step. This
   file is supplied: do not change it. *)

CONSTANTS
    Vals,   \* the values a processor may store; the grader uses two model values
    None    \* a model value: "no value" and "no request"

VARIABLES
    reg,    \* the register's value
    req     \* the value a processor has asked to store, or None

vars == << reg, req >>

Init ==
    /\ reg = None
    /\ req = None

Ask(v) ==
    /\ req = None
    /\ req' = v
    /\ UNCHANGED reg

Store ==
    /\ req # None
    /\ reg' = req
    /\ req' = None

Next ==
    \/ \E v \in Vals : Ask(v)
    \/ Store

Spec == Init /\ [][Next]_vars

\* Witness on the register: it holds a stored value.
Stored == reg # None
=============================================================================
