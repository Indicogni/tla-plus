---
id: 15-05-ex2
tier: core
minutes: 8
lesson: 15-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-05-ex2 · A witness no constraint can fake

**Tier:** core. **Time:** about 8 minutes.

`Wallet.tla` here is the repaired wallet: the server remembers the request id and answers a repeated one without charging. It passes `NoDoubleSpend` honestly. The agent's `CONSTRAINT NoTimeouts` from 15-ai11 would also make it pass, dishonestly, by cutting every retry out of the model. Your job is the line of defence that tells the two apart: a witness that only the real retry path can reach.

1. Run `./tla check 15-05-ex2`. The main cfg stops on a constant with no value.
2. Fill gap g1 in `MCWallet.tla`: `RealWork`, a state the honest model reaches only by doing the retry's real work, and the constrained model never reaches.
3. Fill gap g1 in `MCWallet.cfg`: check `NoRealWork` on `Spec`, with `MaxAttempts = 2` and no constraint.
4. Run the check. On the honest model `NoRealWork` must be violated, and the trace is a retry that got its answer. `MCWallet.gamed.cfg` runs the same check under the agent's constraint, where `RealWork` must be out of reach. `MCWallet.gamed2.cfg` runs it on a model where the client may retry but no retry is ever answered: `RealWork` must be out of reach there too. Leave those files and `Wallet.tla` as they are.

Then answer in `NOTES.md`: name one way an agent could make your witness reachable and still hide a double charge. That is the limit of this defence.

Hints: `HINTS.md`, under "15-05-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/15-distrust-fluent-specs/exercises/05-ex2-a-witness-no-constraint-can-fake/`; open it after you have an answer of your own.

All three cfgs must meet their goals: "goal met: violation NoRealWork" for `MCWallet.cfg`, and "goal met: pass" for `MCWallet.gamed.cfg` and `MCWallet.gamed2.cfg`.

Done when: `./tla check 15-05-ex2` prints "goal met: violation NoRealWork".
