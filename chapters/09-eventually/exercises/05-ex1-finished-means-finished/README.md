---
id: 09-05-ex1
tier: warm-up
minutes: 5
lesson: 09-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 09-05-ex1 · Finished means finished

**Tier:** warm-up. **Time:** about 5 minutes.

A printer works through one job, page by page. When the job is out, nothing else happens, and TLC reports a deadlock in both `PrintJob` cfgs.

1. Run `./tla check 09-05-ex1`. Four cfgs run. Read where the `PrintJob.cfg` trace stops. Is the job done there?
2. Fill gap g1: a `Finished` step that changes nothing and is allowed only once the whole job is out.
3. Run the check. `PrintJob.cfg` and `PrintJob.live.cfg` must pass. `MCPrintJob.cfg` and `MCPrintJob.idle.cfg` run two printers that jam before the job is out, one with the head printing on the second page and one with the head idle and only the last page owed, each with your `Finished` in its `Next`; TLC must still report both deadlocks.

If either `MCPrintJob` cfg passes, your `Finished` lets a jammed printer rest, and it would hide real deadlocks in this spec as well. Lesson 09-05 calls that `CHECK_DEADLOCK FALSE` written inside the spec.

All four cfgs must meet their goals: "goal met: pass" for `PrintJob.cfg` and for `PrintJob.live.cfg`, and "goal met: deadlock" for `MCPrintJob.cfg` and for `MCPrintJob.idle.cfg`. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Hints: `HINTS.md`, under "09-05-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/09-eventually/exercises/05-ex1-finished-means-finished/`; open it after you have a passing answer of your own.

Done when: `./tla check 09-05-ex1` prints "goal met: pass".
