---
id: 07-02-ex2
tier: core
minutes: 8
lesson: 07-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 07-02-ex2 · Two round trips

**Tier:** core. **Time:** about 8 minutes.

App servers record likes on one post in a shared database counter. The model in `LikeCounter.tla` says a like is one step, `Like: likes := likes + 1`. The code does not: it makes one call that reads `likes`, and a second call that writes the new value back.

1. Run `./tla check 07-02-ex2`. Both cfgs pass. The model is green because it promises an atomic increment.
2. Fill gap g1: make the model match the code. One step, labelled `Read`, reads `likes` into the server's local `seen`; the next, labelled `Write`, writes `seen + 1` back. Delete the `\* GAP` marker.
3. Run the check again and read the counterexample. Which interleaving loses a like?

`LikeCounter.solo.cfg` is the course's check of your change: with a single server nobody can race, so every like must still be counted. A change that loses likes for any other reason fails there. Leave that file as it is.

Hints: `HINTS.md`, under "07-02-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/07-pluscal/exercises/02-ex2-two-round-trips/`; open it after you have a passing answer of your own.

Both cfgs must meet their goals: "goal met: violation AllCounted" for `LikeCounter.cfg`, and "goal met: pass" for `LikeCounter.solo.cfg`.

Done when: `./tla check 07-02-ex2` prints "goal met: violation AllCounted".
