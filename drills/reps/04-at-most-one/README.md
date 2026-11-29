---
id: rep-04
tier: rep
minutes: 10
revisit: 05-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-04 · At most one

**Tier:** idiom rep. **Time:** about 10 minutes.

Drivers look down the single track, see it clear, and drive on. The look and the drive are separate steps. Write the property that catches what happens in between.

1. Run `./tla check drills/reps/04-at-most-one`. All three cfgs pass, and TLC warns that `OneOnTrack` is a constant.
2. Fill gap g1 in `SingleTrack.tla`: at most one train is on the track. State it with `\A` over pairs of trains.
3. Run the check. With two trains, `SingleTrack.cfg` must find the violation. `SingleTrack.grader.cfg`, the course's check, runs the same two trains with the fix (`SafeSpec`: a driver drives on only if the track is still clear), so a correct claim must pass there. `SingleTrack.three.cfg`, the course's other check, runs three trains under a rule that lets two onto the track but never three, so a correct claim must be violated there too. Leave those two files as they are.

Before the next run, predict the shortest trace in `SingleTrack.cfg`: how many states, and which actions? The usual wrong answer says "there are no two trains on the track" and forgets that `\A a, b` may pick the same train twice. The grader catches it, and it also catches a claim that the fixed line breaks, such as "no driver is at `clear` while a train is on the track". `SingleTrack.three.cfg` catches a claim weaker than "at most one", such as "not every train is on the track", which means "at most one" only while there are two trains.

Hints: `drills/HINTS.md`, under "rep-04 hint 1" to "hint 3". The solution is in `solutions/drills/reps/04-at-most-one/`; open it after you have an answer of your own. If this felt slow, revisit lesson 05-01.

Done when: `./tla check drills/reps/04-at-most-one` prints "goal met: violation OneOnTrack" for `SingleTrack.cfg` and `SingleTrack.three.cfg`, and "goal met: pass" for `SingleTrack.grader.cfg`.
