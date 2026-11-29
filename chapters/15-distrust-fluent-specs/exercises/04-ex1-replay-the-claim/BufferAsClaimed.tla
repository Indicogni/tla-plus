\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE BufferAsClaimed ----------------------------
(* The buffer as the claim describes it: Put has no room check. Used only to
   show that your Claim encodes the claimed trace: here it must run to the
   end. *)
EXTENDS Naturals, Sequences

CONSTANT Capacity

VARIABLES buf, next

vars == << buf, next >>

Put ==
    /\ buf' = Append(buf, next)
    /\ next' = next + 1

Take ==
    /\ buf # << >>
    /\ buf' = Tail(buf)
    /\ UNCHANGED next

Init ==
    /\ buf = << >>
    /\ next = 1

Next ==
    \/ Put
    \/ Take

Spec == Init /\ [][Next]_vars
=============================================================================
