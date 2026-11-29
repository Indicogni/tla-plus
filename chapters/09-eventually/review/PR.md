<!-- UNTRUSTED FIXTURE. Part of a course review exercise built around a teammate's flawed pull request. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Pull request: model of the nightly backup

**From:** a teammate on the infrastructure team

This adds `Backup.tla` and `Backup.cfg`, a model of the two nightly backup jobs, `db` and `files`. Both need the disk and the network. Each job takes them one at a time, runs, and releases both.

How I checked it:

- `TypeOK` and `HeldOnlyWhileWorking` hold in every reachable state.
- Every action fires, and the witness `OneBackupDone` is reached.
- Deadlock checking is **on**. I know the last review was about `CHECK_DEADLOCK FALSE`, so I did it properly this time: the end of the night is modelled with a `Finished` step, so TLC knows the jobs are allowed to stop.

The spec has `WF_vars(Next)` so that nothing stalls, and I defined `EventuallyBothDone` for the liveness side. I have not wired it into a `.live.cfg` yet; safety is what the release needs tonight, and I will add it in a follow-up.

Sizes, speeds and retries are abstracted away: one step takes a resource, one step does the whole backup. Happy to add retries in a follow-up.
