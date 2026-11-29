---
id: 05-03-ex3
tier: stretch
minutes: 40
lesson: 05-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05-03-ex3 · Boarding queue

**Tier:** stretch. **Time:** about 40 minutes.

A blank page, almost: `BoardingQueue.tla` names the variables, the actions and two witnesses, and you write every body and the cfg.

The gate:

- Passengers join a single queue at the back. A passenger who is already queueing, or has already boarded, cannot join again. The queue holds at most `MaxQueue` people.
- The agent boards whoever is at the front: they leave the queue and are on board.
- Requirements: nobody appears in the queue twice (`NoDuplicates`), and nobody who has boarded is still in the queue (`BoardedLeftQueue`).
- Once every passenger has boarded, nothing more happens. Decide what the cfg should say about that, and say why in a comment.

Steps:

1. Run `./tla check 05-03-ex3`. Read the starter error: TLC says the right side of `\in` is not enumerable. Why can it test `queue \in Seq(Passengers)` in `TypeOK` but not start from it in `Init`?
2. Fill gaps g1 to g6 in `BoardingQueue.tla`, then gap g1 in `BoardingQueue.cfg`: the spec, `Passengers = {p1, p2, p3}`, `MaxQueue = 2`, and every invariant worth checking.
3. Run the check until it passes with full coverage and both witnesses.
4. Break `NoDuplicates` on purpose: remove one guard from `Join` and confirm TLC catches it. Then, from the repository root, run `./tla mutate chapters/05-just-enough-set-theory/exercises/03-ex3-boarding-queue/BoardingQueue.tla` and read the survivors. A mutant that drops a whole action from `Next` cannot break a safety invariant, so those survivors are expected; coverage and the witnesses catch a missing action.

`{queue[i] : i \in 1..Len(queue)}` is the set of passengers in the queue; `Head(s)` is the first element and `Tail(s)` all but the first. Two programming habits bite here: positions count from 1, so `queue[0]` is outside the domain `1..Len(queue)`, and `Head(<< >>)` has no defined value, so taking from the queue needs a guard that it is not empty.

The check also runs three course cfgs; leave the `MC` files as they are. `MCBoardingQueue.cfg` and `MCBoardingQueue.sticky.cfg` each run a gate with one bug, a double join and a `Board` that leaves the passenger queued: your `NoDuplicates` must fail on the first, your `BoardedLeftQueue` on the second. `MCBoardingQueue.stuck.cfg` checks that your `Spec` stops only once everyone has boarded, and boards from the front in joining order. Nothing checks which invariants your own cfg names, so name every one you wrote.

Hints: `HINTS.md`, under "05-03-ex3 hint 1" to "hint 3". The solution is in `solutions/chapters/05-just-enough-set-theory/exercises/03-ex3-boarding-queue/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

All four cfgs must meet their goals, each in its own block of output: "goal met: pass" for `BoardingQueue.cfg` and `MCBoardingQueue.stuck.cfg`, "goal met: violation NoDuplicates" for `MCBoardingQueue.cfg` and "goal met: violation BoardedLeftQueue" for `MCBoardingQueue.sticky.cfg`. Read each block's goal line, not only the last line.

Done when: `./tla check 05-03-ex3` prints "goal met: pass".
