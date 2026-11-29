---
id: 11-02-ex2
tier: core
minutes: 8
lesson: 11-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 11-02-ex2 · The lock's intent

**Tier:** core. **Time:** about 8 minutes.

`LockServer.tla` is a lock server and two clients that talk by messages. Write the one-line intent of a lock, `AtomicLock`, and check it from both sides.

1. Run `./tla check 11-02-ex2`. Both cfgs stop at the first state. `AtomicLock.cfg` reports that your `Init` lets somebody hold the lock at the start; `MCLockServer.cfg` reports that the server's first state is not an initial state of your intent. Read both.
2. Fill gaps g1 to g3 in `AtomicLock.tla`: nobody holds the lock at the start; a client may take it only when it is free; only the holder gives it back. One variable, `holder`.
3. Run the check until both cfgs pass.

The two cfgs pull in opposite directions, and that is the point:

- `AtomicLock.cfg` checks `NoSteal`, the course's property that the lock never passes straight from one client to another, and `StartsFree`, that nobody holds it at the start. An intent so loose that it allows either fails here.
- `MCLockServer.cfg` checks that the real server, seen through `holder <- owner`, is a behavior of your intent, with the witness `ShadowHeld` on the shadow. An intent so tight that the server cannot keep it fails here.

Leave `MCLockServer.tla`, `MCLockServer.cfg`, `LockServer.tla`, and `NoSteal` and `StartsFree` in `AtomicLock.tla`, as they are.

Hints: `HINTS.md`, under "11-02-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/11-refinement/exercises/02-ex2-lock-intent/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 11-02-ex2` prints "goal met: pass".
