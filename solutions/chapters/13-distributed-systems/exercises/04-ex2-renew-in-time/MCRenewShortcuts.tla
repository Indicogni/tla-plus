\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE MCRenewShortcuts -------------------------
(* Evidence for EXPLAIN.md: the README's two shortcuts. SelfRenew extends
   the client's own count without telling the server; NoMarginRenew forgets
   the margin. *)
EXTENDS LeaseLock

SelfRenew(c) ==
    /\ clientLeft[c] > 0
    /\ clientLeft' = [clientLeft EXCEPT ![c] = Duration - Margin]
    /\ UNCHANGED << holder, serverLeft, drift >>

NoMarginRenew(c) ==
    /\ holder = c
    /\ serverLeft > 0
    /\ serverLeft' = Duration
    /\ clientLeft' = [clientLeft EXCEPT ![c] = Duration]
    /\ drift' = 0
    /\ UNCHANGED holder

NextWith(R(_)) ==
    \/ \E c \in Clients : Acquire(c)
    \/ \E c \in Clients : R(c)
    \/ Tick
    \/ SlowTick
    \/ \E c \in Clients : Release(c)

SelfRenewSpec == Init /\ [][NextWith(SelfRenew)]_vars
NoMarginSpec == Init /\ [][NextWith(NoMarginRenew)]_vars
=============================================================================
