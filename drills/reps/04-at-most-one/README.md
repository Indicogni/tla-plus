---
id: rep-04
tier: rep
minutes: 10
revisit: 05-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-04 · At most one

**Tier:** idiom rep. **Time:** about 10 minutes. AI is allowed for reps, as for Warm-up and Core practice; it will not make you faster at the thing a rep trains, and a rep it makes green by editing a cfg is not done.

Drivers look down the single track, see it clear, and drive on. The look and the drive are separate steps. Write the property that catches what happens in between.

1. Run `./tla check drills/reps/04-at-most-one`. Both cfgs pass, and TLC warns that `OneOnTrack` is a constant.
2. Fill gap g1 in `SingleTrack.tla`: at most one train is on the track. State it with `\A` over pairs of trains.
3. Run the check. With two trains, `SingleTrack.cfg` must find the violation. `SingleTrack.grader.cfg`, the course's check, runs the same two trains with the fix (`SafeSpec`: a driver drives on only if the track is still clear), so a correct claim must pass there. Leave that file as it is.

Before the next run, predict the shortest trace: how many states, and which actions? The usual wrong answer says "there are no two trains on the track" and forgets that `\A a, b` may pick the same train twice. The grader catches it, and it also catches a claim stronger than "at most one", such as "nobody has looked while a train is on the track".

Hints: `drills/HINTS.md`, under "rep-04 hint 1" to "hint 3". The solution is in `solutions/drills/reps/04-at-most-one/`; open it after you have an answer of your own. If this felt slow, revisit lesson 05-01.

Done when: `./tla check drills/reps/04-at-most-one` prints "goal met: violation OneOnTrack" for `SingleTrack.cfg` and "goal met: pass" for `SingleTrack.grader.cfg`.
