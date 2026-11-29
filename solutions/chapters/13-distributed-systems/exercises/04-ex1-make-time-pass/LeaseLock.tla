\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE LeaseLock -----------------------------
(* A lock server hands out a lease: the right to act alone for Duration
   ticks. The server and the client each count the ticks down on their own
   clock, and a client's clock may run slow. Time is not a clock reading
   here: each counter says how many ticks are left, and it stops at zero.
   It abstracts away message delay (a grant arrives in the step that makes
   it), clocks that run fast, and what the client does with the lock. *)
EXTENDS Naturals

CONSTANTS
    Clients,    \* the cfgs use {c1, c2}: two clients are enough to overlap
    Duration,   \* the cfgs use 3 ticks: long enough for a slow clock to
                \* lose a tick while the lease is still running
    MaxDrift,   \* the cfgs use 1: during one lease, a client's clock may
                \* fall behind the server's by at most one tick
    Margin      \* ticks a client knocks off its copy of the lease, to stay
                \* on the safe side of drift; the cfg uses 1, as large as
                \* the drift it covers

ASSUME Margin < Duration

None == "none"

\* A counter that stops at zero.
Dec(n) == IF n > 0 THEN n - 1 ELSE 0

VARIABLES
    holder,     \* the client the server granted the lease to, or None after a release
    serverLeft, \* ticks left on the lease by the server's clock; 0 means free
    clientLeft, \* clientLeft[c]: ticks left by c's own clock; c acts while > 0
    drift       \* ticks the clients' clocks have lost during the current lease

vars == << holder, serverLeft, clientLeft, drift >>

TypeOK ==
    /\ holder \in Clients \cup {None}
    /\ serverLeft \in 0..Duration
    /\ clientLeft \in [Clients -> 0..Duration]
    /\ drift \in 0..MaxDrift

Init ==
    /\ holder = None
    /\ serverLeft = 0
    /\ clientLeft = [c \in Clients |-> 0]
    /\ drift = 0

\* When the server's lease has run out, it grants a new one to c. The
\* client starts its own count Margin ticks short.
Acquire(c) ==
    /\ serverLeft = 0
    /\ holder' = c
    /\ serverLeft' = Duration
    /\ clientLeft' = [clientLeft EXCEPT ![c] = Duration - Margin]
    /\ drift' = 0

\* >>> GAP g1 (warm-up): one tick of real time passes and every clock sees it. Possible while any counter is above zero; no counter goes below zero.
Tick ==
    /\ serverLeft > 0 \/ \E c \in Clients : clientLeft[c] > 0
    /\ serverLeft' = Dec(serverLeft)
    /\ clientLeft' = [c \in Clients |-> Dec(clientLeft[c])]
    /\ UNCHANGED << holder, drift >>
\* <<< GAP g1

\* One tick passes on the server's clock while the clients' clocks miss it.
SlowTick ==
    /\ serverLeft > 0
    /\ drift < MaxDrift
    /\ serverLeft' = serverLeft - 1
    /\ drift' = drift + 1
    /\ UNCHANGED << holder, clientLeft >>

\* The holder is done early and says so; the server forgets the lease.
Release(c) ==
    /\ holder = c
    /\ clientLeft[c] > 0
    /\ holder' = None
    /\ clientLeft' = [clientLeft EXCEPT ![c] = 0]
    /\ serverLeft' = 0
    /\ UNCHANGED drift

Next ==
    \/ \E c \in Clients : Acquire(c)
    \/ Tick
    \/ SlowTick
    \/ \E c \in Clients : Release(c)

Spec == Init /\ [][Next]_vars

----------------------------------------------------------------------------
\* Safety: never two clients acting on the lease at once.
NoOverlap ==
    \A c, d \in Clients : (clientLeft[c] > 0 /\ clientLeft[d] > 0) => c = d

\* Witness: a client still acting after its clock lost a tick, the moment
\* where a margin has to be big enough.
ActingAfterDrift == drift = MaxDrift /\ \E c \in Clients : clientLeft[c] > 0

\* Witness: a lease that ran out by itself. Release forgets the holder, so a
\* server that still names one with nothing left got there by ticking down.
ExpiredUnreleased == holder # None /\ serverLeft = 0

=============================================================================
