---
id: 06-02-ex3
tier: stretch
minutes: 40
lesson: 06-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 06-02-ex3 · Job queue

**Tier:** stretch. **Time:** about 40 minutes.

A blank page, almost. `JobQueue.tla` names the variables, the actions and two witnesses; every body is a placeholder. You translate this code into a spec with a hand-written program counter, and write the cfg.

```text
def worker(me):
    while True:
        job = queue.pop_head()   # thread-safe: removes the head, or returns None if empty
        if job is None:
            return
        run(job)
```

`pop_head()` is one indivisible call. Two workers run this loop over the same queue, which starts with jobs 1 to `NumJobs`. The requirements:

- `NoJobTwice`: no job ever runs twice.
- `NoJobLost`: once every worker has gone home, every job has run.

Steps:

1. Run `./tla check 06-02-ex3`. Read the starter error.
2. Decide where the labels go before you write any action. One label per point in the loop where another worker could step in. The skeleton already commits you to three: `"take"`, `"run"` and `"done"`. Say to yourself why `pop_head()` and the `if` share a label.
3. Fill gaps g1 to g8 in `JobQueue.tla`, then gap g1 in `JobQueue.cfg`: the spec, two workers, three jobs, and every invariant worth checking. `Head(s)` and `Tail(s)` from the standard module `Sequences` give the first element of a sequence and the rest.
4. Run the check until it passes with full coverage and both witnesses.
5. Read the trace of `MCJobQueueSplit.cfg`, and ten minutes are well spent here: which job runs twice, and what happens to the job behind it?

The check also runs two course-written cfgs that test your requirements, so that `TRUE` cannot pass for them. `MCJobQueueSplit.cfg` runs your workers against an older library whose `pop_head()` read the head and then removed it in two calls; your `NoJobTwice` must report a violation there. `MCJobQueueDrop.cfg` runs them against a queue that can lose its first job; your `NoJobLost` must report a violation there. Leave the two `MC` files as they are.

Hints: `HINTS.md`, under "06-02-ex3 hint 1" to "hint 3". The solution is in `solutions/chapters/06-concurrency-is-interleaving/exercises/02-ex3-job-queue/`; open it after you have a passing answer of your own.

All three cfgs must meet their goals: "goal met: pass" for `JobQueue.cfg`, "goal met: violation NoJobTwice" for `MCJobQueueSplit.cfg`, and "goal met: violation NoJobLost" for `MCJobQueueDrop.cfg`. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 06-02-ex3` prints "goal met: pass".
