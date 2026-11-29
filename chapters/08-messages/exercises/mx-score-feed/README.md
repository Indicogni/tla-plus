---
id: 08-mx
tier: mixed
minutes: 15
lesson: 08-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-mx · Whichever arrives

**Tier:** mixed. **Time:** about 15 minutes. Off the core clock: this is on the mastery path.

A sports app's server sends numbered score updates to a phone over a set network. A teammate wrote the phone's receive step with `CHOOSE` and says it "takes whichever update arrives". The requirement `ShowsFinalScore` passes with `Updates = 3`, and both witnesses are reached: all three updates can be in flight at once.

1. Run `./tla check 08-mx`. All three cfgs pass: the teammate's `ScoreFeed.cfg`, and the course's two `MCScoreFeed` cfgs.
2. Read `Show`. Does this model allow every arrival the network allows?
3. Rewrite gap g1 so that the phone may take any update in flight, as the teammate meant.
4. Run the check again. The goal for `ScoreFeed.cfg` is the counterexample: the phone ends on an old score.

You are not fixing the phone. You are making the model allow what the network allows, and the counterexample is the review comment.

The two `MCScoreFeed` cfgs are the course's check of your `Show`. Each claims that a state is never reached, and only an out-of-order arrival, which a set network allows, reaches it: `NeverMiddleFirst` and `NeverOldestLast`. A phone that takes whichever update arrives can break both, so yours must. Leave those files as they are.

Hints: `HINTS.md`, under "08-mx hint 1" to "hint 3". The solution is in `solutions/chapters/08-messages/exercises/mx-score-feed/`; open it after you have a passing answer of your own.

All three cfgs must meet their goals: "goal met: violation ShowsFinalScore" for `ScoreFeed.cfg`, and "goal met: violation NeverMiddleFirst" and "goal met: violation NeverOldestLast" for the course's two cfgs.

Done when: `./tla check 08-mx` prints "goal met: violation ShowsFinalScore".
