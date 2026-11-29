---
id: 02-04-ex2
tier: core
minutes: 8
lesson: 02-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 02-04-ex2 · Only at the code

**Tier:** core. **Time:** about 8 minutes.

`DialLock.tla` is the lock from lesson 02-03, with one requirement still to write: whenever the lock is open, the wheels show the code, 2-0-1. The placeholder is `TRUE`, a filter that lets every state through.

1. Run `./tla check 02-04-ex2`. Five blocks appear. The first is the lesson's lock. The other four are the course's broken locks in `MCDialLock.tla`: a lock forced open at every wrong combination, then three locks with one worn wheel each, which also open when the other two wheels are right. Read the TLC warning in the first block. What does TLC think of a requirement that is nothing but `TRUE`?
2. Fill gap g1 in `DialLock.tla`: define `OpenOnlyAtCode` as a filter on states. Decide which connective says "whenever the lock is open", and which one joins the three wheel conditions. Delete the `\* GAP` marker.
3. Run the check again. Your requirement must pass in the lesson's lock, reject every open state of the forced lock (so that block passes), and fail in each worn lock.

Before you run step 3, predict what happens if you join the wheel conditions with `\/` instead of `/\`. Then try it. Which locks let it through, and why? <!-- lint-allow: number reason=a step of this numbered list, not a count -->

Afterwards, in `NOTES.md`: in words, your right-hand side says *every* wheel shows its digit, and the `\/` version says *some* wheel does. Which of `\A` and `\E` matches each? Lesson 02-04 unrolls both.

Leave `MCDialLock.tla`, its cfgs and `DialLock.cfg` as they are: they are the course's test of your requirement, not part of your answer.

Hints: `HINTS.md`, under "02-04-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/02-actions-are-formulas/exercises/04-ex2-only-at-the-code/`; open it after you have a passing answer of your own.

You are done only when all five blocks meet their goals: "goal met: pass" for `DialLock.cfg` and `MCDialLock.forced.cfg`, the line below for each of the three `MCDialLock.worn*.cfg`, and "goal not met" nowhere. A partial answer can print the line below for one worn lock and still miss the others. The starter already ends "5 of 5 checks met their expected outcome", because all five starter outcomes are the expected ones, so read the "goal met" lines, not the count.

Done when: `./tla check 02-04-ex2` prints "goal met: violation OpenOnlyAtCode".
