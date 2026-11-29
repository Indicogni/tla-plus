---
id: 14-05-ex1
tier: warm-up
minutes: 5
lesson: 14-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 14-05-ex1 · Never too long

**Tier:** warm-up. **Time:** about 5 minutes.

The first of the owner's three properties, in words: **a lease never reaches more than `Dur` ticks into the future.** `LeaseKVProps.tla` in this folder holds it as `TRUE`.

1. Run `./tla check 14-05-ex1`. Both cfgs pass. Read the TLC warning about the property: what does TLC think of a claim that is nothing but `TRUE`?
2. Fill gap g1 in `LeaseKVProps.tla`: state the property over the spec's variables, `holder`, `expires` and `now`. Decide whether it should say anything when nobody holds the lease.
3. Run the check again.

`LeaseKVProps.cfg` checks your property on the contract's own spec, where it must hold, with every action firing and both witnesses reached. Two specs test it, each the contract with one change marked in the file. `MCLeaseKVLong.cfg` runs it on `LeaseKVLong.tla`, which lets an early renewal stack time on top of the old expiry. `MCLeaseKVPlusOne.cfg` runs it on `LeaseKVPlusOne.tla`, which grants a renewal one tick more than `Dur`. Your property must catch both, so a bound that is merely generous will not do. Leave the four `MCLeaseKV…` and `LeaseKV…` test files as they are.

If you change only the module and the result does not change, check that you deleted the `\* GAP` marker.

Hints: `HINTS.md`, under "14-05-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/14-specs-meet-code/exercises/05-ex1-never-too-long/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

All three cfgs must meet their goals: "goal met: pass" for `LeaseKVProps.cfg`, "goal met: violation LongCheck" for `MCLeaseKVLong.cfg`, and "goal met: violation PlusOneCheck" for `MCLeaseKVPlusOne.cfg`. The line below is the one to look for first; you are done when every one of them appears.

Done when: `./tla check 14-05-ex1` prints "goal met: violation PlusOneCheck".
