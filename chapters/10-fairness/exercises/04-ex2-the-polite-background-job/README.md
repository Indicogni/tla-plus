---
id: 10-04-ex2
tier: core
minutes: 8
lesson: 10-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10-04-ex2 · The polite background job

**Tier:** core. **Time:** about 8 minutes.

A lock shared by a foreground process `A` and a background job `B`. To keep the foreground snappy, `B` is polite: it takes the lock only while `A` is idle. A teammate checked `NoStarvation` under `SFSpec`, strong fairness on every action, and it passed. They want to ship.

Your job is to write `HonestSpec`, the fairness the real system has, and see what the pass was resting on. The real system runs on a preemptive time-slicing scheduler with no strict priorities, which is designed to give this promise: a thread that can run, and stays able to run, eventually runs. That is still an assumption, and you will write it down. Nobody has to ask for the lock.

1. Run `./tla check 10-04-ex2`. Four cfgs run. `PoliteLock.cfg` passes under the starter's `HonestSpec == SFSpec`. `MCPoliteLock.cfg` fails: it is the course's check that `HonestSpec` assumes no more than a real scheduler gives, and `SFSpec` assumes more.
2. Fill gap g1 with the scheduler's promise, quantified over the processes. Decide for each action whether it is the process's own choice or the system's job, and give fairness only to the second kind.
3. Run the check. Now `PoliteLock.cfg` must report `NoStarvation` violated: read the lasso and say which process starves, and why weak fairness on its `Acquire` did not save it. `MCPoliteLock.cfg` must pass. `PoliteLock.progress.cfg` and `MCPoliteLock.floor.cfg` must pass too: they check that your fairness is not too weak. Under the scheduler's promise, someone waiting means someone gets the lock, and the foreground process `A`, which `B` always gives way to, never starves.

Leave `MCPoliteLock.tla` and the three course cfgs as they are.

Then write one sentence for the teammate: what the `SFSpec` pass was assuming about the world, and which change to the design would remove the starvation.

Hints: `HINTS.md`, under "10-04-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/10-fairness/exercises/04-ex2-the-polite-background-job/`; open it after you have a passing answer of your own.

All four cfgs must meet their goals: "goal met: property NoStarvation" for `PoliteLock.cfg`, and "goal met: pass" for `PoliteLock.progress.cfg`, `MCPoliteLock.cfg` and `MCPoliteLock.floor.cfg`.

Done when: `./tla check 10-04-ex2` prints "goal met: property NoStarvation".
