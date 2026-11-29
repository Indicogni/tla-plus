<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Here is a lease-based lock in `LeaseLock.tla`, with `LeaseLock.cfg`.

Time is a bounded counter `clock`, so no real clock is needed. `lease[c]` is the tick at which client `c`'s lease runs out, and a lease is live while `lease[c] > clock`. A client may also release early.

Mutual exclusion follows from the guard on `Acquire`: a client can only take the lock when its lease is not live, so a client never holds two leases, and a new lease is granted only once the old one has run out. `MutualExclusion` states this as an invariant over every pair of clients.

The witness `HandedOver` covers the interesting case: one client's lease has ended and another client holds the lock, so the lock really does pass between clients.

The cfg uses two clients, `LeaseTime = 2` and `MaxClock = 3`, which is enough for one lease to expire and a second to be granted.
