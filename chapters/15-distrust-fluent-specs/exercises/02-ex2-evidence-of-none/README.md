---
id: 15-02-ex2
tier: core
minutes: 8
lesson: 15-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-02-ex2 · Evidence of none

**Tier:** core. **Time:** about 8 minutes.

An assistant wrote `Vault.tla`, a vault door with a several-key rule, and claimed it correct. It did not write the rule down as a property, and it wrote no cfg. This time the spec has no flaw. Your job is the evidence.

1. Run `./tla check 15-02-ex2`. TLC stops on a constant with no value.
2. Fill gap g1 in `Vault.tla`: the rule, "the door is open only if every key is turned", as the state predicate `Safe`.
3. Fill gap g1 in `Vault.cfg`: the constants, and every invariant worth checking. Use enough keys that "every key" and "some key" are different claims.
4. Run the check until it passes with full coverage and the witness `Opened` reached.

The check also runs two course cfgs. `Vault.grader.cfg` checks your `Safe` on the vault as written: it must pass. `MCVault.cfg` checks it on a broken vault that opens one key early, when every key but one is turned: it must fail. A `Safe` that is `TRUE` passes the first and survives the second. Leave both files and `MCVault.tla` as they are.

Hints: `HINTS.md`, under "15-02-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/15-distrust-fluent-specs/exercises/02-ex2-evidence-of-none/`; open it after you have a passing answer of your own.

All three cfgs must meet their goals: "goal met: pass" for `Vault.cfg` and `Vault.grader.cfg`, and "goal met: violation Safe" for `MCVault.cfg`. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 15-02-ex2` prints "goal met: pass".
