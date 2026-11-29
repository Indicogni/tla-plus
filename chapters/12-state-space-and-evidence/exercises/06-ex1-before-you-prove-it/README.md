---
id: 12-06-ex1
tier: warm-up
minutes: 5
lesson: 12-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-06-ex1 · Before you prove it

**Tier:** warm-up. **Time:** about 5 minutes.

`BankTransferTyped.tla` is the module from `specs/apalache/`. A teammate plans to prove `MoneyConserved` with TLAPS, by induction like `HourClockProof.tla`. Before anyone spends an afternoon in the prover, run the induction step with TLC.

1. Run `./tla check 12-06-ex1`. `MCBankTransferTyped.cfg` starts from every typed state where `StepInv` holds and takes one step. With `StepInv == MoneyConserved`, it finds a counterexample to induction. Read its first state: what is in flight, and who is it going to?
2. Fill gap g1 in `MCBankTransferTyped.tla`: add the conjunct a proof would need.
3. Run again. Both cfgs must pass.

Leave `BankTransferTyped.tla` and both cfgs as they are.

Hints: `HINTS.md`, under "12-06-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/12-state-space-and-evidence/exercises/06-ex1-before-you-prove-it/`.

Both cfgs must meet their goals, `MCBankTransferTyped.cfg` and `MCBankTransferTyped.reach.cfg`: the line below appears once for each.

Done when: `./tla check 12-06-ex1` prints "goal met: pass".
