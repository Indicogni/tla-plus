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
2. Fill gap g1: make the model match the code, with one label per database call, named `Read` and `Write`. Delete the `\* GAP` marker.
3. Run the check again and read the counterexample. Which interleaving loses a like?

`LikeCounter.solo.cfg` is the course's check of your change: one server, on a post that already has `Start = 2` likes. Nobody can race, so every like must still be counted, and a change that miscounts without a race fails there. Leave that file as it is.

Hints: `HINTS.md`, under "07-02-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/07-pluscal/exercises/02-ex2-two-round-trips/`; open it after you have a passing answer of your own.

Done when: `./tla check 07-02-ex2` prints "2 of 2 checks met their expected outcome".
