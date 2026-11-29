---
id: 15-03-ex2
tier: core
minutes: 8
lesson: 15-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-03-ex2 · A witness for a jammed arm

**Tier:** core. **Time:** about 8 minutes.

Some mutants cannot be killed by any invariant. The jammed turnstile in `MCTurnstile.tla` has no `Push` at all: coins go in and nobody gets through. Every safety property of the real turnstile, `Accounted` included, holds on it, because removing behaviors can only make an invariant easier to satisfy. A witness can still tell the two apart.

1. Run `./tla check 15-03-ex2`. The main cfg stops on a constant with no value.
2. Fill gap g1 in `Turnstile.tla`: a witness `W`, a state the real turnstile reaches and the jammed one never can.
3. Fill gap g1 in `MCTurnstile.cfg`: check `NotW` on the real turnstile, `Spec`. You are writing by hand what `./tla` writes for every `@witness`.
4. Run the check. On the real turnstile `NotW` must be violated, and the trace is the evidence. `MCTurnstile.jammed.cfg` checks `NotW` on the jammed one, where it must pass. Leave that file and `MCTurnstile.tla` as they are.

Hints: `HINTS.md`, under "15-03-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/15-distrust-fluent-specs/exercises/03-ex2-a-witness-for-a-jammed-arm/`; open it after you have an answer of your own.

Both cfgs must meet their goals: "goal met: violation NotW" for `MCTurnstile.cfg`, and "goal met: pass" for `MCTurnstile.jammed.cfg`.

Done when: `./tla check 15-03-ex2` prints "goal met: violation NotW".
