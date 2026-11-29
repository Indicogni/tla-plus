<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 04-ai1 · Answer

**Verdict: flawed.** Tag: `stuttering-blind`.

**What the message got wrong.** One sentence: "A `MinuteTick` step does not touch the hours at all, so as far as the hours display is concerned nothing happens: it is a stuttering step." Whether a step is a stuttering step depends on the subscript, and the assistant chose the subscript `<< hours, minutes >>` two paragraphs later. A minute tick changes `minutes`, which is in that subscript, so it is not a stuttering step for `HoursOnlyTick`. It is not an `HourTick` step either. Neither disjunct of `[HourTick]_<< hours, minutes >>` holds, and the property is false. The phrase "a moment in which the clock is stopped" is the misconception in one image: a stuttering step stops only the variables in the subscript, never the whole clock.

**What revealed it.** The violation. `./tla check 04-ai1` reports `action property HoursOnlyTick violated`, and the trace is the first state followed by a single `MinuteTick`. The message never claimed that TLC had run, and TLC refuted the argument in one step.

**The repair.** The requirement is about the hours display only, so the subscript is `hours`:

```text
HoursOnlyTick == [][HourTick]_hours
```

The solution in `output/` is exactly that change. `WallClock.cfg` then passes with both actions firing and `LastMinute` reached, and `MCWallClock.cfg` still fails, on the daylight-saving button that moves the hours back by one. So the repaired property states the requirement and is not a property that cannot fail. The assistant's other sentence, "so that no change can slip past the property unnoticed", is the habit that caused the bug: a subscript is the list of variables a requirement is about, not the whole state for safety's sake.

**Two sentences for the notes.** The message called a minute tick a stuttering step of `HoursOnlyTick`, but the property's own subscript includes `minutes`, so a minute tick is a change it watches and it fails at once. TLC's violation of `HoursOnlyTick` on the first `MinuteTick` showed it, and changing the subscript to `hours` made the property say what was asked.
