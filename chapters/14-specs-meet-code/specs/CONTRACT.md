<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Contract: the lease-guarded register

The contract for lessons 14-05 and 14-06. Implementations `impl/lease_a.py` to `impl/lease_d.py` were written against this file and the two modules it names. It is an example of the shape a contract takes in this course, not a template you must copy word for word.

## What the service does

One register, initially 0, and one lease on it. A client acquires the lease when it is free, holds it for `Dur` ticks, may renew it while it holds it, and may release it early. Only the holder of a lease that has not run out may write the register. Time is a counter the service ticks; "the lease has run out" means `now >= expires`. Nothing here depends on a wall clock.

## Files and owners

| File | What it is | Who may change it |
|---|---|---|
| `LeaseKV.tla` | the spec: every behavior the service may have | the owner of the service |
| `LeaseKVProps.tla` | the properties: what the owner requires, stated over the spec's variables | the owner of the service |
| `LeaseKVTrace.tla` and its cfgs | the acceptance test: how a log is checked against the spec | the owner of the service |
| `CONTRACT.md` | this file: scope, interface, logging plan, acceptance | the owner of the service |
| `impl/*.py` | an implementation | the implementer, human or agent |

An implementation's pull request changes files in the last row only. A pull request that also changes a file above it is two pull requests, and the first needs the owner's review on its own.

## Interface

Every request names a client and is answered at once, with `ok` true or false.

| Request | Granted when (in `LeaseKV.tla`) | Effect when granted |
|---|---|---|
| `acquire(c)` | `Free`: nobody holds a lease that has not run out | `c` holds a lease until `now + Dur` |
| `renew(c)` | `Valid(c)`: `c` holds a lease that has not run out | the lease runs until `now + Dur` |
| `write(c, v)` | `Valid(c)` | the register holds `v` |
| `release(c)` | `Valid(c)` | nobody holds the lease |
| `tick` | always, until `MaxTime` in a model | `now` goes up by one |

The guards in this table are the formulas in `LeaseKV.tla`. Where a comment in that file and a formula disagree, the formula is the contract.

## Properties

`LeaseKVProps.tla` states three requirements, independent of how the actions are written:

- `LeaseNeverTooLong`: a lease never reaches more than `Dur` ticks into the future.
- `NoWriteWithoutLease`: the register changes only while someone holds a lease that has not run out.
- `NoRenewAfterExpiry`: the same lease is extended only before it runs out.

## Logging plan

The implementation writes one JSON record per request and per tick, through the `log` callback, at the moment the answer is decided:

| Event | Record |
|---|---|
| tick | `{"op":"tick","t":5}`, with the new value of `now` |
| acquire, renew | `{"op":"renew","c":"c1","t":4,"ok":true,"exp":7}`; `exp` only when granted |
| write | `{"op":"write","c":"c1","t":4,"ok":true,"v":2}` |
| release | `{"op":"release","c":"c1","t":4,"ok":false}` |

`t` is the service's clock when it decided. A refused request is logged too: the TraceSpec checks that the spec would have refused it.

## Acceptance

A build is accepted when all of these pass, run by CI with networking disabled:

1. `./tla check chapters/14-specs-meet-code/specs/LeaseKVProps.cfg`: the properties hold on the spec, with every action firing and both witnesses reached.
2. For each implementation and each seed CI lists, `./tla validate <impl> --seed <k>` reports "trace accepted". The TraceSpec checks the properties during every replay.
3. Every committed log in `impl/fixtures/` that names the implementation is accepted.

An acceptance covers the seeds that ran. It does not cover runs that were not logged.

This is the procedure a team's CI would run. The course's own CI runs the first step and replays the committed logs that its cfgs name.

## Out of scope

The network, retries, client caches, how the register is stored, clock skew between machines, and more than two clients in the model. A change to any of these is a change to the contract.
