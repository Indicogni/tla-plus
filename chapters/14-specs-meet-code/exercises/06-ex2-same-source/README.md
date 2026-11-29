---
id: 14-06-ex2
tier: core
minutes: 8
lesson: 14-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 14-06-ex2 · Same source

**Tier:** core. **Time:** about 8 minutes.

`AgentLeaseTrace.tla` is the TraceSpec from lesson 14-06's scenario, written from the same reading of the contract as implementation B. Its matchers restate the rules as that reading has them. Provenance: curated. Its cfgs check `TypeOK` and acceptance, and none of the owner's properties.

1. Run `./tla check 14-06-ex2`. The agent's TraceSpec accepts B's seed 8 log, which the owner's TraceSpec rejects. Do not touch the matchers.
2. Fill gap g1 in `AgentLeaseTrace.tla`: bring the owner's three properties from `LeaseKVProps` into this module, through the instance `LK` that the module already has. Name them `ContractLeaseNeverTooLong`, `ContractNoWriteWithoutLease` and `ContractNoRenewAfterExpiry`.
3. Fill gap g2 in all three cfgs: check the three properties during the replay. One is a state predicate; two are action properties. Each kind has its own cfg keyword.
4. Run the check again. B's replay must now fail on the owner's renewal property, and A's must still be accepted.

`AgentLeaseTrace.cfg` replays B's seed 8 log, which must now fail on the renewal property. `AgentLeaseTrace.a.cfg` replays A's, so that a definition that rejects good runs does not pass. `AgentLeaseTrace.long.cfg` replays `lease-long-grant.ndjson`, a hand-written log from a server that grants a five-tick lease; the agent's acquire matcher copies the expiry from the log, so only `LeaseNeverTooLong` can catch it. The agent's write matcher already requires a valid lease, so no log can make `NoWriteWithoutLease` fail through these matchers; check it anyway.

Then answer in `NOTES.md`: the agent's `MatchRefused` checks only that nothing changed. What kind of wrong implementation would it accept, and why would none of the owner's properties catch it?

Hints: `HINTS.md`, under "14-06-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/14-specs-meet-code/exercises/06-ex2-same-source/`; open it after you have a passing answer of your own.

You are done when all three cfgs meet their goals: "goal met: property LK!NoRenewAfterExpiry" for `AgentLeaseTrace.cfg`, "goal met: trace-accepted" for `AgentLeaseTrace.a.cfg`, and "goal met: violation ContractLeaseNeverTooLong" for `AgentLeaseTrace.long.cfg`.

Done when: `./tla check 14-06-ex2` prints "goal met: property LK!NoRenewAfterExpiry".
