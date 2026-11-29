---
id: 11-01-ex1
tier: warm-up
minutes: 5
lesson: 11-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 11-01-ex1 · Ask the fine model

**Tier:** warm-up. **Time:** about 5 minutes.

The lesson's question was: can the client be told "done" while the backup is behind the primary? Only `ReplicatedKV` can even state it. Now ask it.

1. Run `./tla check 11-01-ex1`. All three cfgs pass, because the starter's `AckMeansCopied` is `TRUE`.
2. Fill gap g1 in `ReplicatedKV.tla`: whenever an ack is in flight to the client, the backup holds exactly what the primary holds. An ack is a message in `net` whose `type` is `"ack"`.
3. Run the check. Before you read the trace, write down which action you expect in its last step.

The check also runs two course tests of your claim, both in `MCReplicatedKV.tla`. In `MCReplicatedKV.cfg` the backup crashes only while no ack is in flight. There the answer is "never", so a claim that states the question must pass; a stricter claim, such as "the backup always equals the primary", fails. In `MCReplicatedKV.early.cfg` the backup never crashes, both copies start with every key written, and the backup acks a sync before it installs the copy. There the client is told "done" while the backup is behind but not empty, so a claim that states the question must fail; a weaker claim, such as "some key agrees" or "the backup is not empty", passes. The two tests catch those mistakes; they do not catch every claim that differs from the question. Leave the three `MCReplicatedKV` files as they are.

Hints: `HINTS.md`, under "11-01-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/11-refinement/exercises/01-ex1-ask-the-fine-model/`; open it after you have an answer of your own.

All three cfgs must meet their goals: "goal met: violation AckMeansCopied" for `ReplicatedKV.cfg` and `MCReplicatedKV.early.cfg`, and "goal met: pass" for `MCReplicatedKV.cfg`. You are done when every cfg prints its "goal met" line and none prints "goal not met" or "starter state". The run's last line, "3 of 3 checks met their expected outcome", is no sign of that: the untouched starter prints it too. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 11-01-ex1` prints "goal met: violation AckMeansCopied".
