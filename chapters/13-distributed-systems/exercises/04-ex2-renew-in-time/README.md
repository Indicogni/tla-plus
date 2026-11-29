---
id: 13-04-ex2
tier: core
minutes: 8
lesson: 13-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 13-04-ex2 · Renew in time

**Tier:** core. **Time:** about 8 minutes.

A lease that cannot be renewed makes every holder start over from `Acquire`, and risks losing the lock to someone else in between. `LeaseLock.tla` has a `Renew(c)` action, and it is a placeholder.

1. Run `./tla check 13-04-ex2`. The grader passes with a coverage gap: `Renew` never fires. Your cfg stops with an error: a constant has no value.
2. Fill gap g1 in `LeaseLock.tla`. The server agrees to a renewal only while its own count says that `c` holds a lease that has not run out. Both sides then start a fresh lease, the client `Margin` ticks short as before, and the drift budget starts again.
3. Fill gap g1 in `LeaseLock.cfg`. Its checks are fixed below the gap; you write the model: the behavior spec, two clients, `Duration = 3`, `MaxDrift = 1`, and the smallest `Margin` that drift needs. The lesson derived it.
4. Run the check until both cfgs pass with full coverage and `ActingAfterDrift` reached.

`LeaseLock.grader.cfg` is the course's check of your `Renew`. Beside `NoOverlap` it checks `RenewIsAGrant`, an action property about `Renew` itself. Leave it as it is. Then try two shortcuts and read what TLC says about each: a client that extends its own count without telling the server, and a renewal that forgets the margin.

The grader cannot tell whether your `Renew` restarts the drift budget, because a state right after a renewal looks exactly like a state right after a grant. Read your action against the second step yourself. The guard on `serverLeft` is a different case: leave it out and no behavior changes, because a renewal at zero is the same step as an `Acquire`. Only `RenewIsAGrant`, which reads your definition, notices. That is the redundant-guard pattern `13-ai2` asks you to explain.

Hints: `HINTS.md`, under "13-04-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/13-distributed-systems/exercises/04-ex2-renew-in-time/`; open it after you have a passing answer of your own.

Both cfgs must meet their goal, "goal met: pass". If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 13-04-ex2` prints "goal met: pass".
