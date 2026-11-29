<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The two implementations: model answer

Record numbers count log records, not file lines: `./tla validate` skips the two comment records at the top of each file.

## `orch_a-seed2.ndjson`: accepted

```sh
./tla validate --log capstones/agent-orchestrator/impl/fixtures/orch_a-seed2.ndjson
```

The trace is accepted: every record matched, and `Safety` and the refinement held at every step of the replay (`spec/MCOrchestratorTrace.cfg`, `@expect: trace-accepted`). The run is worth reading because it passes through the two situations the requirements are about:

- Record 8 is a retry of `t1` with key 1, after record 6 already ran that key. The worker's first request was resolved, but it did not know whether the deploy had run, so it called again.
- Record 9 crashes `w1`, which held `t1`. Record 11 hands `t1` back to `w1`, and record 15 is a call from the restarted worker. It still carries key 1, because the key lives in the planner's row, not in the worker.
- Record 13 is the tool recognising the repeat (`"ran":false`). `t1` was deployed once.

What the acceptance covers: this one run. It says nothing about runs that were not logged. `./tla validate orch_a --seed k` for other seeds is how you gather more.

## `orch_b-seed4.ndjson`: rejected at record 9

```sh
./tla validate --log capstones/agent-orchestrator/impl/fixtures/orch_b-seed4.ndjson
```

`./tla validate` reports the first divergence at record 9 (`spec/MCOrchestratorTrace.b4.cfg`, `@goal: trace-rejected at=9` in the starter):

```
{"op":"call","task":"t3","key":2,"spent":2}
```

After record 8 the spec has `key[t3] = 1`: the key was made on the first call and never changes. Record 9 is a retry that carries key 2. No `Call(t3)` of the spec can produce it, so no behavior matches the log from here on.

The bug is in `orch_b.py`: the key is stored on each `DeployRequest`, and a retry builds a new request, so it takes a new number from the call counter. The rest of the log shows what that costs. Records 8, 10 and 12 are three `"ran":true` executions for `t3`: the team paid for three preview environments for one task. The tool did its job, deduplicating by key; the planner gave it three different keys.

Two things to notice:

- The TraceSpec stops at the first record that breaks the contract, which comes before the double charge. That is the point of checking the call record's key: the divergence is reported where the code went wrong, not where the money went.
- A log of `orch_b` with no retry would be accepted: a task's first call takes the same number in both designs. This implementation passes every run in which each task calls once, which is why a test suite without retries would not have caught it. Nothing went wrong in this run either: no request was lost and no worker crashed.

## `orch_a-nodedupe-seed2.ndjson`: rejected at record 13

```sh
./tla check capstones/agent-orchestrator/spec/MCOrchestratorTrace.nodedupe.cfg
```

The same run as `orch_a-seed2`, except that the simulated tool was started with `--no-dedupe`. Record 13 is the repeat of key 1, and the tool reports `"ran":true`: it deployed `t1` a second time. Your spec's `Execute` does not deploy a key already in `seen`, so no behavior matches. The planner did nothing wrong; the world broke the one promise the contract takes on trust. That is the answer to the rubric's question about switching deduplication off: requirement 1 fails at the first repeat that reaches the tool, and no planner code can prevent it. The TraceSpec is how you would find out, provided the tool's answer is in the log.

## If your verdicts differ

These are the verdicts the course saw when it planted each mistake in the reference spec and ran the three trace cfgs in `spec/`. To reproduce one, make the change in a stage copy (README, "Checking as you go") with your trace files beside it.

- `orch_b-seed4` is rejected at record 10, not 9: your `MatchCall` does not pin the key the record carries. Record 10 is the tool running key 2, which is not on your spec's wire. The verdict is right and the place is late: it points at the tool, when the mistake was the planner's.
- `orch_a-seed2` is rejected at record 8, and the replay of `orch_b-seed4` gets past record 9 and then violates your `Safety`: your `Call` makes a new key on every call. Record 8 is the first retry; your spec wants key 3 there. (A `Call` that refuses to retry once the key has run is rejected at record 8 too, for a different reason; the state before the record tells them apart.)
- `orch_a-seed2` is rejected at record 13, and the replay of `orch_a-nodedupe-seed2` matches 13 records and then violates your `Safety`: your `Execute` deploys again for a key already in `seen`, so the record's `"ran":false` disagrees with your spec.
- `orch_a-nodedupe-seed2` is accepted: your `MatchExecute` does not compare `"ran"` with what your spec's `Execute` did. It is the only committed log in which the two disagree.
- `orch_a-seed2` is rejected at record 15: your `Crash` clears the key, and the restarted worker's call carries the old one.
