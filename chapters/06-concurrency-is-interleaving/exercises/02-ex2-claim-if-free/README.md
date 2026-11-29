---
id: 06-02-ex2
tier: core
minutes: 8
lesson: 06-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 06-02-ex2 · Claim if free

**Tier:** core. **Time:** about 8 minutes.

The board is moving into a database. The claim becomes one conditional update:

```text
UPDATE board SET owner = :me WHERE task = :t AND owner IS NULL
```

The database runs the test and the write as one indivisible operation, and reports whether a row changed. The worker's code becomes:

```text
def worker(me):
    while True:
        free = [t for t in TASKS if board[t] is None]   # pick
        if not free:
            return                                      # give up
        t = choose(free)
        if claim_if_free(t, me):                        # claim: test and write, one step
            work(t)                                     # work
        # else: someone beat us to it; go back to the board
```

`TaskBoard.tla` already has a second action at label `"claim"`, `BackOff(w)`, for the "someone beat us to it" branch. You change two things.

1. Run `./tla check 06-02-ex2`. The starter is the lesson's board, and it fails the same way.
2. Fill gap g1: `Claim(w)` may happen only if nobody's name is on the picked task.
3. Fill gap g2: `BackOff(w)` happens when someone's name is already there. It writes nothing on the board, forgets the task, and sends the worker back to `"pick"`.
4. Run the check until it passes, with every action firing and both witnesses reached. The cfg also checks `BackOffOnlyWhenTaken`: a worker backs off only when the database really turned it away.

The witness `Bumped` is a worker standing at `"claim"` in front of a task someone else already owns. It shows that the race really happens in this model, so your test in `Claim` is doing work.

Hints: `HINTS.md`, under "06-02-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/06-concurrency-is-interleaving/exercises/02-ex2-claim-if-free/`; open it after you have an answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 06-02-ex2` prints "goal met: pass".
