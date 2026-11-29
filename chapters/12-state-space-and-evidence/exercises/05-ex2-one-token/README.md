---
id: 12-05-ex2
tier: core
minutes: 8
lesson: 12-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-05-ex2 · One token

**Tier:** core. **Time:** about 8 minutes.

`TokenRing.tla` passes one token round a ring of three nodes by message. Only the holder may write to the shared log, and `OneHolder` says at most one node holds the token. It holds in every reachable state. It is not inductive.

1. Run `./tla check 12-05-ex2` and read the induction check's trace. Where was the token in its first state?
2. Fill gap g1 in `TokenRing.tla`: an `Inv` that implies `OneHolder` and that no step can break. Ask where else, besides a holder, the token can be.
3. Run again. Both cfgs must pass.

Two wrong answers to try in a copy, so that you see what catches them: `Inv == OneHolder /\ Cardinality(net) <= 1` (still not inductive), and `Inv == OneHolder /\ net = {}` (false as soon as the first token is sent).

Hints: `HINTS.md`, under "12-05-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/12-state-space-and-evidence/exercises/05-ex2-one-token/`.

Both cfgs must meet their goals, `MCTokenRing.cfg` and `TokenRing.cfg`: the line below appears once for each.

Done when: `./tla check 12-05-ex2` prints "goal met: pass".
