---
id: 14-05-ex2
tier: core
minutes: 8
lesson: 14-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 14-05-ex2 · Renew in time

**Tier:** core. **Time:** about 8 minutes.

The owner's third property, in words: **the same lease is extended only before it runs out.** "The same lease" means the holder and the grant time stay as they were. The lesson's contributor wants `Renew` to need only `holder = c`. The property is how the owner says no without reading every future pull request by hand.

1. Run `./tla check 14-05-ex2`. Every cfg passes, which is the problem.
2. Fill gap g1 in `LeaseKVProps.tla`: state `NoRenewAfterExpiry` as an action property, over the variables `holder`, `granted`, `expires` and `now` and their primed versions. Do not mention `Renew`: lesson 14-05 showed what a property that restates an action checks.
3. Fill gap g2 in `LeaseKVProps.cfg`: name the property, so that CI checks it on the spec. An action property is not an invariant; use the cfg keyword for temporal properties.
4. Run the check again.

`LeaseKVProps.cfg` checks your property on the contract's spec, where it must hold with every action firing and both witnesses reached. `MCLeaseKVContract.cfg` checks it there too, whatever your cfg names, so a property that the contract itself breaks fails even if g2 is left out. Two specs test it, and it must fail on both. `MCLeaseKVLateRenew.cfg` runs it on the contributor's `LeaseKVLateRenew.tla`; a property written over `Renew` passes there. `MCLeaseKVEdgeRenew.cfg` runs it on `LeaseKVEdgeRenew.tla`, which lets the holder renew in the very tick its lease runs out. The contract counts a lease as run out when `now >= expires`, so that renewal is late too. Leave the six `MCLeaseKV…` and `LeaseKV…` test files as they are.

Hints: `HINTS.md`, under "14-05-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/14-specs-meet-code/exercises/05-ex2-renew-in-time/`; open it after you have a passing answer of your own.

You are done when all four cfgs meet their goals: "goal met: pass" for each of `LeaseKVProps.cfg` and `MCLeaseKVContract.cfg`, and "goal met: property Learner!NoRenewAfterExpiry" for each of `MCLeaseKVEdgeRenew.cfg` and `MCLeaseKVLateRenew.cfg`.

Done when: `./tla check 14-05-ex2` prints "goal met: property Learner!NoRenewAfterExpiry".
