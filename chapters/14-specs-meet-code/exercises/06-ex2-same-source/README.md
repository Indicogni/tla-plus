---
id: 14-06-ex2
tier: core
minutes: 8
lesson: 14-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 14-06-ex2 · Same source

**Tier:** core. **Time:** about 8 minutes.

`AgentLeaseTrace.tla` is the TraceSpec that the agent wrote in the same session as implementation B, from the same reading of the contract. Its matchers restate the rules as the agent understood them. Provenance: curated. Its cfgs check `TypeOK` and acceptance, and none of the owner's properties.

1. Run `./tla check 14-06-ex2`. The agent's TraceSpec accepts B's seed 8 log, which the owner's TraceSpec rejects. Do not touch the matchers.
2. Fill gap g1 in `AgentLeaseTrace.tla`: bring the owner's three properties from `LeaseKVProps` into this module, through the instance `LK` that the module already has. Name them `ContractLeaseNeverTooLong`, `ContractNoWriteWithoutLease` and `ContractNoRenewAfterExpiry`.
3. Fill gap g2 in both cfgs: check the three properties during the replay. One is a state predicate; two are action properties. Each kind has its own cfg keyword.
4. Run the check again. B's replay must now fail on the owner's renewal property, and A's must still be accepted.

`AgentLeaseTrace.cfg` replays B's seed 8 log; `AgentLeaseTrace.a.cfg` replays A's, so that a fix that rejects everything does not pass.

Then answer in `NOTES.md`: the agent's `MatchRefused` checks only that nothing changed. What kind of wrong implementation would it accept, and why would none of the owner's properties catch it?

Hints: `HINTS.md`, under "14-06-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/14-specs-meet-code/exercises/06-ex2-same-source/`; open it after you have a passing answer of your own.

Both cfgs must meet their goals: "goal met: property LK!NoRenewAfterExpiry" for `AgentLeaseTrace.cfg`, and "goal met: trace-accepted" for `AgentLeaseTrace.a.cfg`.

Done when: `./tla check 14-06-ex2` prints "goal met: property LK!NoRenewAfterExpiry".
