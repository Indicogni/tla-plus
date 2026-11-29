<!-- UNTRUSTED FIXTURE. Part of a course review exercise built around a teammate's flawed pull request. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Pull request: primary failover for the replicated store

**From:** a teammate on the storage team

Until now `ReplicatedKV` assumed the primary never fails, which was the biggest gap in the model. This adds `Failover`: the primary goes away, the backup is promoted to primary, and a fresh, empty backup joins. Messages in flight are delivered to whoever holds each role afterwards, which matches how our service discovery works.

One subtlety I handled: an empty backup is never promoted. If the backup has just restarted after a crash, promoting it would bring the store up with no data at all, so `Failover` requires `backup # Empty`.

How I checked it:

- `ReplicatedKV.cfg`: no violation of `TypeOK`, every action fires (six now, including `Failover`), and `BackupFull` is reached.
- The state space grows a lot, as you would expect when a failure can happen at any point, but the check still finishes in a few seconds.

Nothing else in the module changed. Follow-up: model a failover while a sync is being written, which I think is the next interesting race.
