\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCHalfTick ----------------------------
(* Evidence for EXPLAIN.md: two wrong Ticks. ServerTick ticks only the
   server's count; ClientTick ticks only the clients'. *)
EXTENDS LeaseLock

ServerTick ==
    /\ serverLeft > 0
    /\ serverLeft' = Dec(serverLeft)
    /\ UNCHANGED << holder, clientLeft, drift >>

ClientTick ==
    /\ \E c \in Clients : clientLeft[c] > 0
    /\ clientLeft' = [c \in Clients |-> Dec(clientLeft[c])]
    /\ UNCHANGED << holder, serverLeft, drift >>

NextWith(T) ==
    \/ \E c \in Clients : Acquire(c)
    \/ T
    \/ SlowTick
    \/ \E c \in Clients : Release(c)

ServerTickSpec == Init /\ [][NextWith(ServerTick)]_vars
ClientTickSpec == Init /\ [][NextWith(ClientTick)]_vars
=============================================================================
