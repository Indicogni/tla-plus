\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE LeaseLock -----------------------------
(* The lesson's lease, with renewal: the holder may ask the server to
   extend its lease before it runs out. The server and the client each count
   the ticks down on their own clock, and a client's clock may run slow.
   It abstracts away message delay (a request and its answer happen in one
   step), clocks that run fast, and what the client does with the lock. *)
EXTENDS Naturals

CONSTANTS
    Clients,    \* the cfgs use {c1, c2}: two clients are enough to overlap
    Duration,   \* the cfgs use 3 ticks: long enough for a slow clock to
                \* lose a tick while the lease is still running
    MaxDrift,   \* the cfgs use 1: during one lease, a client's clock may
                \* fall behind the server's by at most one tick
    Margin      \* ticks a client knocks off its copy of the lease, to stay
                \* on the safe side of drift; the grader uses 1

ASSUME Margin < Duration

None == "none"

\* A counter that stops at zero.
Dec(n) == IF n > 0 THEN n - 1 ELSE 0

VARIABLES
    holder,     \* the client the server granted the lease to, or None after a release
    serverLeft, \* ticks left on the lease by the server's clock; 0 means free
    clientLeft, \* clientLeft[c]: ticks left by c's own clock; c acts while > 0
    drift       \* ticks the clients' clocks have lost since the last grant or renewal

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

\* One tick of real time passes, and every clock sees it.
Tick ==
    /\ serverLeft > 0 \/ \E c \in Clients : clientLeft[c] > 0
    /\ serverLeft' = Dec(serverLeft)
    /\ clientLeft' = [c \in Clients |-> Dec(clientLeft[c])]
    /\ UNCHANGED << holder, drift >>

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

\* >>> GAP g1 (core): the holder renews. The server agrees only while its own count says c holds a lease that has not run out; both sides then start a fresh lease, and the drift budget starts again.
Renew(c) ==
    /\ holder = c
    /\ serverLeft > 0
    /\ serverLeft' = Duration
    /\ clientLeft' = [clientLeft EXCEPT ![c] = Duration - Margin]
    /\ drift' = 0
    /\ UNCHANGED holder
\* <<< GAP g1

Next ==
    \/ \E c \in Clients : Acquire(c)
    \/ \E c \in Clients : Renew(c)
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

\* The course's check of your Renew (LeaseLock.grader.cfg): a renewal is a
\* grant to the current holder while the server's lease is still running,
\* and the client's count restarts Margin ticks short. The guard on
\* serverLeft changes no behavior here: without it, a renewal at zero is the
\* same step as an Acquire. This property checks your definition anyway.
RenewIsAGrant ==
    [][\A c \in Clients :
          Renew(c) => /\ holder = c
                      /\ serverLeft > 0
                      /\ clientLeft'[c] = Duration - Margin]_vars

=============================================================================
