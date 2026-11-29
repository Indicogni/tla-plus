---
id: 05-03-ex3
tier: stretch
minutes: 40
lesson: 05-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05-03-ex3 · Boarding queue

**Tier:** stretch. **Time:** about 40 minutes.

A blank page, almost. `BoardingQueue.tla` names the variables, the actions and two witnesses; every body is a placeholder. You write the rest, including the cfg.

The gate:

- Passengers join a single queue at the back. A passenger who is already queueing, or has already boarded, cannot join again. The queue holds at most `MaxQueue` people.
- The agent boards whoever is at the front: they leave the queue and are on board.
- Requirements: nobody appears in the queue twice (`NoDuplicates`), and nobody who has boarded is still in the queue (`BoardedLeftQueue`).
- Once every passenger has boarded, nothing more happens. Decide what the cfg should say about that, and say why in a comment.

Steps:

1. Run `./tla check 05-03-ex3`. Read the starter error: TLC says the right side of `\in` is not enumerable. Why can it test `queue \in Seq(Passengers)` in `TypeOK` but not start from it in `Init`?
2. Fill gaps g1 to g6 in `BoardingQueue.tla`, then gap g1 in `BoardingQueue.cfg`: the spec, `Passengers = {p1, p2, p3}`, `MaxQueue = 2`, and every invariant worth checking.
3. Run the check until it passes with full coverage and both witnesses.
4. Break `NoDuplicates` on purpose: remove one guard from `Join` and confirm TLC catches it. Then, from the repository root, run `./tla mutate chapters/05-just-enough-set-theory/exercises/03-ex3-boarding-queue/BoardingQueue.tla` and read the survivors.

`{queue[i] : i \in 1..Len(queue)}` is the set of passengers in the queue. `Head(s)` is the first element of a sequence and `Tail(s)` is all but the first. Two slips come from programming habits. Sequences count from 1, so `queue[0]` asks for a point outside the domain `1..Len(queue)`, the same mistake as asking a chart of seats for a show in 05-02. And `Head(<< >>)` and `Tail(<< >>)` have no defined value, so an action that takes from the queue needs a guard that the queue is not empty.

The check also runs `MCBoardingQueue.cfg` and `MCBoardingQueue.sticky.cfg`, the course's tests of your two requirements. Each runs a gate with one bug: a passenger who joins twice, and a `Board` that leaves the passenger in the queue. Your `NoDuplicates` must fail on the first and your `BoardedLeftQueue` on the second. Leave the `MC` files as they are. Nothing checks which invariants your own cfg names, so name every one you wrote.

Hints: `HINTS.md`, under "05-03-ex3 hint 1" to "hint 3". The solution is in `solutions/chapters/05-just-enough-set-theory/exercises/03-ex3-boarding-queue/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

All three cfgs must meet their goals, each in its own block of output: "goal met: pass" for `BoardingQueue.cfg`, "goal met: violation NoDuplicates" for `MCBoardingQueue.cfg` and "goal met: violation BoardedLeftQueue" for `MCBoardingQueue.sticky.cfg`. Read each block's goal line, not only the last line.

Done when: `./tla check 05-03-ex3` prints "goal met: pass".
