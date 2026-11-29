<!-- UNTRUSTED FIXTURE. Part of a course review exercise built around a teammate's flawed pull request. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Pull request: quorum commit for the replicated settings store

**From:** a teammate on the storage team

This adds `QuorumCommit.tla` and `QuorumCommit.cfg`, a first model of how the settings store commits one write. Replicas acknowledge the write as they store it, and the leader commits once a majority has acknowledged. `Durable` states the property we care about: a committed write is on a majority, so losing any minority of replicas cannot lose it.

Majorities are defined once, as every subset of the replicas that is more than half of them, so the commit rule reads almost like the design doc: "commit once some majority has acknowledged the write".

How I checked it:

- `TypeOK` and `Durable` hold in every reachable state.
- Coverage is complete: `Ack`, `Commit` and `Finished` all fire.
- The witness `WriteCommitted` is reached.

I kept the cfg to one replica so the check is instant in CI. The majority logic is written over any set of replicas, so the count should not matter.

Crash and recovery come in a follow-up.
