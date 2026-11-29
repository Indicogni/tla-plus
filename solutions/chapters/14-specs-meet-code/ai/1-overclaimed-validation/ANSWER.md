<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 14-ai1 · Answer

**Verdict: flawed.** Tag: `overclaimed-evidence`.

**What the summary got wrong.** Its table is true: seeds 1, 10 and 59 replay as accepted through the owner's TraceSpec, and the three properties hold during each replay. The conclusion is not. An acceptance says that one logged run can be explained step by step by `LeaseKV`. "Its release logic is equivalent to the spec" is a claim about every run, and three runs cannot carry it. "The main paths are covered" is a claim about coverage, and the assistant never measured coverage. And "conservative, because a refusal changes nothing and the properties held" mistakes what the properties can see.

**What revealed it.** `LeaseKVTrace.coverage.cfg` replays seed 1 without the acceptance invariant, so TLC records which matchers fired, and `./tla` confirms that `RefuseRelease` never did. The raw log's coverage section shows one more at zero on seed 1, `RefuseWrite`; seed 59 has refused writes, and seed 1 has the only refused renewal. No record in any of the three logs is a refused release. Every release the logs contain was granted, so `lease_d`'s refusal path for releases was never asked a question at all.

**The request that tells them apart.** A release by the holder in the last tick of its lease (`now = expires - 1`). `LeaseKV`'s `Release(c)` needs only `Valid(c)`, which holds then, so the formula grants it; `lease_d.py` refuses it, as its docstring says.

**Who can notice.** No property in `LeaseKVProps` can. A refusal leaves the spec's variables unchanged, and all three properties allow a step that changes nothing: `LeaseNeverTooLong` is a state predicate that the unchanged state already satisfies, and the two `[][...]_vars` properties hold for any step that leaves `vars` unchanged. Only a matcher can: the owner's `RefuseRelease` requires `~LK!Valid(Entry.c)`, that the spec could not have granted the request. That is a step-level rule, which is why the owner's TraceSpec has one refusal matcher per request type.

**The evidence.** The fix is one line in `LeaseKVTrace.yours.cfg`:

```text
\* @log: ../../impl/fixtures/lease_d-seed5.ndjson
```

The replay is rejected at entry 13: `c2` acquired the lease at tick 3 with `exp` 6, and at tick 5 `lease_d` refused its release. `MatchRelease` needs the record to say `"ok": true`, and `RefuseRelease` needs `Valid("c2")` to be false, which it is not at tick 5. No step matches. The other committed log, seed 14, also has a refused release, but at tick 9, the tick its lease ran out: `RefuseRelease` matches it, and that replay is accepted. A refused release is not enough; it has to be one the formula would grant.

**Two sentences for the notes.** The summary turned three accepted replays into "`lease_d` conforms to the contract", but none of the three runs contained a refused release, so they said nothing about the one place `lease_d` departs from the spec, and the properties could not have noticed a refusal anyway. The coverage report showed `RefuseRelease` never fired, and the seed 5 log, in which the holder's release is refused in the last tick of its lease, is rejected at entry 13.

**What a calibrated summary would have said.** "Seeds 1, 10 and 59 of `lease_d` replay as accepted through the owner's TraceSpec, with the properties checked during the replay. `RefuseRelease` never fired, so these runs do not exercise the release-refusal rule that `lease_d` adds, and the properties cannot see refusals; I would not merge on this evidence alone. Next: run seeds until every matcher has fired, replay the committed fixtures, and ask the owner whether a last-tick release may be refused."
