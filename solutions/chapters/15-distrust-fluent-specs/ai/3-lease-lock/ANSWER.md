<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-ai3 · Answer

**Verdict: flawed.** Tag: `missing-enabling-condition`.

**What revealed it.** The item's own cfg: TLC reports a violation of `MutualExclusion` in two steps: one client acquires a lease, and then the other acquires one while the first lease is still live. Two clients hold the lock at clock 0.

**Where the argument broke.** The message's first claim is true: `Acquire(c)` requires that `c`'s own lease is not live, so a client never holds two leases. The conclusion, "a new lease is granted only once the old one has run out", needs a different guard: one about every client's lease, not the caller's. The argument checked the guard against the wrong sentence of the requirement. No sentence in it is false; the step between two of them is.

**The repair.** `Acquire(c)` requires `\A d \in Clients : ~Live(d)`: nobody holds a live lease. The repaired spec, `output/LeaseLock.tla` in this folder, passes with two clients, `LeaseTime = 2` and `MaxClock = 3`; all three actions fire, and `HandedOver` is reached, so the lock really passes from one client to another after a lease ends. A fix that makes the lock unreachable after the first lease, for example by never letting a lease end, would keep `MutualExclusion` and fail that witness.

**Two sentences for the notes.** `Acquire` checked only the caller's own lease, so a second client could take the lock while the first client's lease was live, and TLC showed it in two steps. The message's true statement about the guard did not support its conclusion, which needed the guard to look at every client's lease.
