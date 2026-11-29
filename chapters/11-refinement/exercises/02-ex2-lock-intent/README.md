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

1. Run `./tla check 11-02-ex2`. `AtomicLock.cfg` deadlocks; `MCLockServer.cfg` reports that the server's very first state is not an initial state of your intent. Read both.
2. Fill gaps g1 to g3 in `AtomicLock.tla`: nobody holds the lock at the start; a client may take it only when it is free; only the holder gives it back. One variable, `holder`.
3. Run the check until both cfgs pass.

The two cfgs pull in opposite directions, and that is the point:

- `AtomicLock.cfg` checks `NoSteal`, the course's property that the lock never passes straight from one client to another. An intent so loose that it allows that fails here.
- `MCLockServer.cfg` checks that the real server, seen through `holder <- owner`, is a behavior of your intent, with the witness `ShadowHeld` on the shadow. An intent so tight that the server cannot keep it fails here.

Neither cfg pins down `Init`: the server starts with no owner, which a looser `Init` also allows, and `NoSteal` judges only steps. Make yours say exactly what step 2 says. <!-- lint-allow: number reason=a step number of this README's list, not a count -->

Leave `MCLockServer.tla`, `MCLockServer.cfg` and `LockServer.tla` as they are.

Hints: `HINTS.md`, under "11-02-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/11-refinement/exercises/02-ex2-lock-intent/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 11-02-ex2` prints "goal met: pass".
