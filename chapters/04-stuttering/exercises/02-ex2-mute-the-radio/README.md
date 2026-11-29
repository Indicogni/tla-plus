---
id: 04-02-ex2
tier: core
minutes: 8
lesson: 04-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 04-02-ex2 · Mute the radio

**Tier:** core. **Time:** about 8 minutes.

A clock radio has an hour display and a volume knob. The question the cfg asks is the one from the lesson: is the display a valid hour clock? `ClockRadio.tla` brings in `HourClock` and checks `HourSteps`, the step half of the hour clock's spec: every step is an hour clock step or leaves `hr` alone.

1. Run `./tla check 04-02-ex2` and read the trace of `ClockRadio.cfg`, the first block, to its last step. Which action broke the hour clock's rule?
2. The radio could mute in its very first state too, and TLC did not complain there. Why not? Look at the value of `hr` there.
3. Fill gap g1: the mute button silences the radio and is not a clock button.
4. Run the check again. The cfg's `@coverage` line names all four actions, so deleting `Mute` from `Next` is not a fix. The second block is `ClockRadio.mute.cfg`, which the course wrote: it checks the button's own rules at the foot of the module: `MuteKeepsHour`; `MuteGoesSilent`, that every `Mute` step leaves the radio silent; and `MuteSilences`, that a playing radio can always be muted. Leave it as it is. Why is the hour clock's spec alone not enough? Ask what `HourSteps` would say about a `Mute` that moved the hour on by one.

The volume actions say `UNCHANGED hr`. To the hour clock they are stuttering steps, whatever they do to the volume. That is the lesson.

Hints: `HINTS.md`, under "04-02-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/04-stuttering/exercises/02-ex2-mute-the-radio/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Both cfgs must meet their goals: "goal met: pass" for each.

Done when: `./tla check 04-02-ex2` prints "goal met: pass".
