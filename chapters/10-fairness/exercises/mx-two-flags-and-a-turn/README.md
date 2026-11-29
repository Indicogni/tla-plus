---
id: 10-mx
tier: mixed
minutes: 20
lesson: 10-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10-mx · Two flags and a turn

**Tier:** mixed. **Time:** about 20 minutes. Off the core clock: this is on the mastery path.

Two processes guard a critical section with no lock at all: two flags and a shared `turn` variable. Each step writes at most one shared variable, and the wait reads both `flag` and `turn` in one step, a simplification of the textbook loop, which reads them one at a time. A process that wants in raises its flag, writes `turn`, and then waits until the other process does not want in, or `turn` says it may go.

1. Run `./tla check 10-mx`. Both cfgs fail. `Peterson.cfg` reports `Mutex` violated. `Peterson.live.cfg` reports `NoStarvation` violated.
2. Read the safety trace first. Write down, in the order the trace shows, the two writes to `turn` and the two entries. Who wrote `turn` last, and who did that write let in?
3. Read gap g1. When both processes want in, the write to `turn` decides who goes first. Is the starter's write polite or greedy?
4. Fix the one placeholder line.
5. Run the check. Both cfgs must pass, with every action firing and the witness `OneWaits` reached.

Then look at `LiveSpec`. It has weak fairness on every step after `SetFlag`, and nothing stronger. Why is weak fairness enough here, when a plain lock needed strong fairness? Find the moment in the protocol after which the waiting process's `Enter` stays enabled until it happens.

Two flags and a turn is Gary L. Peterson's 1981 mutual-exclusion algorithm (*Myths About the Mutual Exclusion Problem*); this model and its names are the course's own.

Hints: `HINTS.md`, under "10-mx hint 1" to "hint 3". The solution is in `solutions/chapters/10-fairness/exercises/mx-two-flags-and-a-turn/`; open it after you have a passing answer of your own.

Done when: `./tla check 10-mx` prints "2 of 2 checks met their expected outcome".
