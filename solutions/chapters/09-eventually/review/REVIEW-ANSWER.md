<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 09-review · Answer

**The flaw.** The two jobs take the two resources in opposite orders: `db` takes the disk, then the network; `files` takes the network, then the disk. If each takes its first resource, each waits for the other's for ever. That is a real deadlock, and the spec cannot leave it.

**What hid it.** `Finished == UNCHANGED vars` has no guard, so it is a `Next` step in every state, including the stuck one. TLC's deadlock check asks whether some `Next` step is possible, and in every state one is: the step that changes nothing. Deadlock checking was on, and it could never fire. The teammate avoided `CHECK_DEADLOCK FALSE` in the cfg and wrote the same thing into the spec.

**How TLC shows it.** `Backup.live.cfg` reports `EventuallyBothDone` violated, with a trace that ends in stuttering. Under `WF_vars(Next)` a behavior may stutter for ever only where no real step is possible, so every counterexample ends in the same state: each job holding its first resource, both waiting. The safety cfg could not see it: no state breaks an invariant, and the deadlock report was silenced.

**The fix.** Two changes, both in `Backup.tla`. Give both jobs the same order, disk first, so neither can hold one resource while waiting for a job that holds the other. And guard `Finished` with `\A j \in Jobs : pc[j] = "done"`, so that a stuck night is reported as a deadlock again. The solution's `Backup.tla` has both, and both cfgs pass with every action firing and `OneBackupDone` reached. On that fix the course's `MCBackup.cfg` also passes (no job runs without both resources, or takes one the other holds), and `MCBackup.jam.cfg` reports a deadlock on a night when the network refuses the files job: the guard lets a stuck night reach the deadlock check. Fixing the lock order alone fails that jam check, because the unguarded `Finished` still hides the stuck night. The guard on its own would not fix the night, but it makes the safety cfg tell the truth: `GuardedBackup.tla` in this folder is the teammate's spec with only the guard added, and its safety run reports the deadlock.

**A review comment.**

> The two jobs take the disk and the network in opposite orders, so on a bad night each holds one and waits for the other for ever; the unguarded `Finished` step hides that from TLC's deadlock check, because "do nothing" is a legal next step in every state. I found it by adding the liveness cfg for `EventuallyBothDone`, which ends in a stutter with both jobs half-way, and then reading why the safety cfg had stayed quiet. Please have both jobs take the disk first, and guard `Finished` so it is allowed only when both jobs are done; with both changes TLC finds no violation in either cfg.
