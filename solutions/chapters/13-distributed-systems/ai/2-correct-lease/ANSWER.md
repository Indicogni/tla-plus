<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 13-ai2 · Answer

**Verdict: correct.** The claim is true, and it is scoped to the model that was checked.

**Evidence, sentence by sentence.**

- "No violation of `TypeOK`, `Exclusive` or `OwnerAgrees`": confirmed by `./tla check 13-ai2`, with `Clients = {c1, c2}`, `Term = 3`, `MaxLag = 1` and `Guard = 1`.
- "Every action fires": confirmed by `./tla`'s line `coverage: all 5 actions fired`.
- "Both witnesses are reached": confirmed. `ActingWhileLagged` matters most: a client really acts after its clock has lost a tick, which is the only moment the guard has work to do. `ExpiredWithoutDrop` shows that leases run out on their own, not only by release.
- "What this does not cover": accurate. The prediction about larger lag is labelled as unchecked, which is the right way to make it. `MCRenewableLease.morelag.cfg` in this folder checks it: with `MaxLag = 2` and `Guard = 1`, `Exclusive` is violated. `MCRenewableLease.noguard.cfg` checks the other half of the dependence: with `Guard = 0`, it is violated too. The guard is load-bearing, and the claim is about `MaxLag = 1` only, as the message says.

**The mutation report.** `Exclusive` kills the mutants that break the lease directly: `Grant` with its guard replaced by `TRUE` (a grant while a lease is running), and an `Init` in which a client starts out believing it holds a lease. The survivors fall into four groups:

- *Guards of `Renew` replaced or loosened.* None of these breaks anything. The guards on `owner` and on `srvTicks` are implied by the third one: while a client may act, the service names it as owner and has at least as many ticks left. `MCRenewableLease.cfg` checks that invariant, `LocalWithinService`, and finds no violation. Loosening the third guard to `localTicks[c] >= 0` lets a client renew right after its own count ran out, while the service still names it as owner with time left, which is safe. Those guards would matter in a model with message delay or more lag, where the client's view and the service's can disagree. That is worth a comment in the review, not a rejection.
- *A dropped disjunct of `Next`* (`Grant` or `Renew`). Fewer behaviours can only make an invariant easier to satisfy. Without `Grant` the item's own cfg would report a deadlock in the initial state: mutation runs turn deadlock checking off, and the item's cfg does not. `MCRenewableLease.nogrant.cfg` checks it. Without `Renew` nothing fails: renewal is a feature, not a safety property, and no invariant can demand that it exists.
- *`Tick` frame mutants.* Each one adds `srvTicks' = srvTicks` next to `srvTicks' = Down(srvTicks)`, which only a state with nothing left on the service's clock can satisfy. In that state no client may act, so `Tick` is never enabled and time passes only by lagging ticks. Leases then never run out, which keeps `Exclusive` easy. The item's cfg catches this with coverage, which a mutation run does not check.
- *Harmless changes.* An initial service clock of 1 with no owner is a stale lease that expires before anyone is granted one. `Tick` enabled with every counter at zero adds steps that change nothing.

**Three pieces of evidence for a review.** Coverage is full, and the witness `ActingWhileLagged` is reached; the guard is shown to be load-bearing (`MCRenewableLease.noguard.cfg` and `.morelag.cfg` fail); and every mutation survivor is explained, most of them by the invariant `LocalWithinService`, which holds.

A review should also ask what bounds `MaxLag` in production. GC pauses and suspended VMs count as lag. Without a bound, the resource needs a fencing token (13-04, 16-05). Correct for the model is not the same as safe to deploy.
