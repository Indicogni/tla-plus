\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE RenewableLease ---------------------------
(* A lease service for a single lock, with renewal. The service and each
   client count the remaining ticks of a lease on their own clocks. Client
   clocks may lag the service's clock by a bounded amount per lease period,
   so a client stops trusting its lease Guard ticks early. Remaining time is
   a countdown, never an absolute timestamp, which keeps the model finite.
   Not modelled: message delay, fast clocks, client crashes. *)
EXTENDS Naturals

CONSTANTS
    Clients,    \* model values; checked with {c1, c2}
    Term,       \* lease length in ticks; checked with 3
    MaxLag,     \* ticks a client clock may lose per lease period; checked with 1
    Guard       \* ticks a client subtracts from its copy; checked with 1

ASSUME Guard < Term

NoOne == "noone"

Down(n) == IF n > 0 THEN n - 1 ELSE 0

VARIABLES
    owner,      \* who the service believes holds the lease, or NoOne
    srvTicks,   \* ticks left by the service's clock
    localTicks, \* localTicks[c]: ticks left by c's clock; c may act while > 0
    lag         \* ticks client clocks have lost in the current period

vars == << owner, srvTicks, localTicks, lag >>

TypeOK ==
    /\ owner \in Clients \cup {NoOne}
    /\ srvTicks \in 0..Term
    /\ localTicks \in [Clients -> 0..Term]
    /\ lag \in 0..MaxLag

Init ==
    /\ owner = NoOne
    /\ srvTicks = 0
    /\ localTicks = [c \in Clients |-> 0]
    /\ lag = 0

Grant(c) ==
    /\ srvTicks = 0
    /\ owner' = c
    /\ srvTicks' = Term
    /\ localTicks' = [localTicks EXCEPT ![c] = Term - Guard]
    /\ lag' = 0

Renew(c) ==
    /\ owner = c
    /\ srvTicks > 0
    /\ localTicks[c] > 0
    /\ srvTicks' = Term
    /\ localTicks' = [localTicks EXCEPT ![c] = Term - Guard]
    /\ lag' = 0
    /\ UNCHANGED owner

Tick ==
    /\ srvTicks > 0 \/ \E c \in Clients : localTicks[c] > 0
    /\ srvTicks' = Down(srvTicks)
    /\ localTicks' = [c \in Clients |-> Down(localTicks[c])]
    /\ UNCHANGED << owner, lag >>

LagTick ==
    /\ srvTicks > 0
    /\ lag < MaxLag
    /\ srvTicks' = srvTicks - 1
    /\ lag' = lag + 1
    /\ UNCHANGED << owner, localTicks >>

Drop(c) ==
    /\ owner = c
    /\ localTicks[c] > 0
    /\ owner' = NoOne
    /\ srvTicks' = 0
    /\ localTicks' = [localTicks EXCEPT ![c] = 0]
    /\ UNCHANGED lag

Next ==
    \/ \E c \in Clients : Grant(c)
    \/ \E c \in Clients : Renew(c)
    \/ Tick
    \/ LagTick
    \/ \E c \in Clients : Drop(c)

Spec == Init /\ [][Next]_vars

\* At most one client may act on the lease at any time.
Exclusive ==
    \A c, d \in Clients : (localTicks[c] > 0 /\ localTicks[d] > 0) => c = d

\* A client that may act is the one the service believes holds the lease.
OwnerAgrees ==
    \A c \in Clients : localTicks[c] > 0 => owner = c

\* Witnesses.
ActingWhileLagged == lag = MaxLag /\ \E c \in Clients : localTicks[c] > 0
ExpiredWithoutDrop == owner # NoOne /\ srvTicks = 0
=============================================================================
