---
id: 16-03-ex2
tier: core
minutes: 8
lesson: 16-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 16-03-ex2 · Name the environment

**Tier:** core. **Time:** about 8 minutes.

`Payments.tla` has an agent that already does its part: one key per intent, reused on every retry. Whether the payments service honours the key is the constant `ServiceDedupes`, and the starter's service ignores it.

1. Run `./tla check 16-03-ex2`. Both cfgs stop before any state: the constants have no values.
2. Fill gap g1 in `Payments.tla`: the service takes a request off the wire and replies; it charges the card, unless it deduplicates and has seen the key before.
3. Fill gap g1 in each cfg. `Payments.cfg` is the world where the service deduplicates; `Payments.nodedupe.cfg` is the world where it does not. Each checks the spec, both constants (with room for one retry), `TypeOK` and `AtMostOnce`.
4. Before you run it, predict both verdicts.

Hints: `HINTS.md`, under "16-03-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/16-specifying-agentic-systems/exercises/03-ex2-name-the-environment/`; open it after you have a passing answer of your own.

Both cfgs must meet their goals: "goal met: pass" for `Payments.cfg`, and "goal met: violation AtMostOnce" for `Payments.nodedupe.cfg`.

Done when: `./tla check 16-03-ex2` prints "goal met: pass".
