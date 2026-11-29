<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 04 · Stuttering and the shape of a spec

Three hints per exercise, review, AI item and gate. Open one at a time, and try again after each. Hint 3 is nearly the answer but never the whole formula. A gate passed with hint 3 open counts as "passed with help".

Each lesson also has "check your explanation": a good answer and a weak answer to its EXPLAIN IT prompts, with a line on why the weak one is weak. You grade your own notes; nobody else does.

### 04-01-ex1 hint 1

TLC reads the steps of a system out of the box in `Spec`. This `Spec` has no box, so nothing in it says how to leave the first state, and TLC refuses to start.

### 04-01-ex1 hint 2

The shape is the same in every spec of this course: `Init`, "and", "always", then the next-state action in square brackets with a subscript. The subscript is the tuple of every variable, which the module already defines.

### 04-01-ex1 hint 3

Copy the shape of `Spec` from `specs/HourClock.tla`. Nothing else in the ferry changes, and delete the `\* GAP` marker.

### 04-01-ex2 hint 1

The deadlock trace ends with the bell rung and the dial at zero. That is the timer's finished state, and in that state no action can fire. Which steps should still be possible there?

### 04-01-ex2 hint 2

`Done` already says `UNCHANGED vars`. What it lacks is a guard: the condition under which a step that changes nothing is part of the design. The gap's comment says when.

### 04-01-ex2 hint 3

Replace `FALSE` with a guard on the variable that records the bell. A guard on nothing, or on `TRUE`, would let every state stutter, and `MCEggTimer.cfg` would no longer find the jammed dial. A guard on the dial instead of the bell fails `MCEggTimer.silent.cfg`, where the dial reaches zero and the bell never rings.

### 04-02-ex1 hint 1

Read TLC's error to the end: it names the action and the variable that action leaves without a value.

### 04-02-ex1 hint 2

`UNCHANGED side` says what happens to `side` and nothing about `cars`. A step that changes nothing about the ferry must say so for both variables.

### 04-02-ex1 hint 3

`UNCHANGED` takes a tuple, and the module already defines the tuple of all the ferry's variables. `MCFerryWait.cfg` starts the ferry in every state it can be in, and fails if a `Wait` step changes anything there. Then compare the distinct count with the 04-01-ex1 solution: `[Next]_vars` allowed these steps all along.

### 04-02-ex2 hint 1

The trace ends with a `Mute` step. Compare `hr` before and after it, and ask what the hour clock's step rule allows.

### 04-02-ex2 hint 2

The first state already has `hr = 12`, so a `Mute` there leaves `hr` unchanged: a stuttering step for the hour clock. The problem appears only once the clock has moved on.

### 04-02-ex2 hint 3

A radio button should leave the clock exactly as it was. Replace the line that sets `hr'` with the same kind of conjunct that `Louder` and `Quieter` use for `hr`. A `Mute` that moved the hour on by one would satisfy `HourSteps`, and `ClockRadio.mute.cfg` is there to catch it.

### 04-03-ex1 hint 1

The trace's last step is a `Board`. The harbour master does not care about boarding. Which variable did that step change, and is that variable in `SideRule`'s subscript?

### 04-03-ex1 hint 2

The subscript is the list of variables a property is about. The harbour master's rule is about one variable only.

### 04-03-ex1 hint 3

Replace `vars` with the variable that says which bank the ferry is at. `Cross` stays in the box. `MCFerry.cfg` then fails, as it should, on the drifting ferry.

### 04-03-ex2 hint 1

A property of the form `[][A]_v` has two choices in it: the action `A` that may change things, and the variables `v` it watches. Write the requirement as "`v` changes only by `A`".

### 04-03-ex2 hint 2

Two buttons change the channel, and the rule names both. A step that keeps the channel where it was has nothing to answer for, whatever it does to power or volume.

### 04-03-ex2 hint 3

The subscript lists only the variables whose changes the product manager restricts. With `vars` as the subscript, `Television.cfg` fails on the first press of the power button. A box that says only "power and volume stay put" fails `MCTelevision.guide.cfg`, where a guide button jumps two channels.

### 04-03-ex3 hint 1

Write `TypeOK` and `Init` first, make `Spec` the usual shape, and leave every action `FALSE`. Get a run with one state, then add one action at a time.

### 04-03-ex3 hint 2

Every action must give a value to all three variables, directly or with `UNCHANGED`. `Lower` changes one variable and nothing else, even though opening the gates would save time.

### 04-03-ex3 hint 3

`RoadSafe` is an implication between two state conditions. `BridgeBehindGates` is a box whose action talks about the gates in both states of the step, before and after, and whose subscript is the variable whose moves you are restricting. `MCDrawbridge.cfg` checks it on an operator who hurries. The cfg needs `SPECIFICATION`, the constant, two `INVARIANT` lines and one `PROPERTY` line.

### 04-04-ex1 hint 1

The window changed on the step from `hr = 12` to `hr = 1`. `HalfRule` allows it to change only on the step from `hr = 11` to `hr = 12`.

### 04-04-ex1 hint 2

The new value of `half` depends on the old value of `hr`: on one particular hour it flips, and on every other hour it stays as it was.

### 04-04-ex1 hint 3

Write `half'` with `IF` on the old `hr`: in one branch the flip the starter already has, in the other the old value of `half`. Do not read `hr'` in that line; write every new value from old ones. A window that only ever sets "pm" fails `HalfFlips`: at midnight it must flip back.

### 04-04-ex2 hint 1

`TickMinute` waits for `sec = 59`, and `TickHour` waits for `min = 59`. In the first state neither holds, and `TickSecond` is still `FALSE`.

### 04-04-ex2 hint 2

`TickSecond` has a guard, a new value for `sec`, and `UNCHANGED` for the two hands it does not move. After g1, read TLC's error: `TickHour` does not say what happens to `sec`.

### 04-04-ex2 hint 3

`TickHour` needs the same two extra conjuncts that `TickMinute` has: a guard on the second hand, and its new value. Without the guard, the hour hand can move as soon as minute 59 begins, and `MinuteOnTheMinute` notices. A `TickSecond` that wraps past 59 by itself fails `SecondsCarry`: the minute hand has to move when the second hand comes round.

### 04-review hint 1

Run all four cfgs. Compare `Scoreboard.cfg`, the teammate's, which does not check the league's rule, with `Scoreboard.fixed.cfg`. They differ by one line. What does that line ask TLC to check?

### 04-review hint 2

Read the failing trace to its last step. Which action changed the score, and is that action a goal?

### 04-review hint 3

At half time the board moves to the second half. Look at what `EndHalf` does to the two scores. Fix the action, then add the property line to the teammate's cfg, and leave the rule as it is.

### 04-ai1 hint 1

The message never says that TLC ran. Find the one sentence that the whole argument rests on, and ask what a TLC run would have to show for it to be true.

### 04-ai1 hint 2

The message calls a minute tick "a stuttering step". Stuttering for which subscript? Write down the variables in `HoursOnlyTick`'s subscript and what a minute tick does to each.

### 04-ai1 hint 3

The requirement is about the hours display only. Change the subscript, not the action. `MCWallClock.cfg` must still fail afterwards, on the clock whose hours can go back.

### 04-gate hint 1

Write `PressStartStop` and `Tick` first, then `Next` and `Spec` in the shape of every spec in this chapter, and run your cfg. Add `PressLap` last: it has two cases, running and stopped.

### 04-gate hint 2

`PressLap` can be written with `IF running THEN … ELSE …` for each variable it changes. Write every new value from old, unprimed values. `LapRecorded` needs the watch to start, tick at least once, and record a lap while running.

### 04-gate hint 3

A tick or a Start/Stop press must pass your `Safety`, whatever it does to `elapsed` or `running`. A lap display that changes in any step that is not a Lap/Reset press must fail it, including a press of some other button. If you write the rule with your own `PressLap`, a bug inside `PressLap` passes it; the hidden checks look at `PressLap` itself.

### 04-gate-twin hint 1

Write `TurnKey` and `Drive` first, then `Next` and `Spec` in the shape of every spec in this chapter, and run your cfg. Add `PressTrip` last: it has two cases, engine on and engine off.

### 04-gate-twin hint 2

`Drive` changes two counters and leaves the ignition alone. `PressTrip` can be written with `IF ignition THEN … ELSE …`. Write every new value from old, unprimed values. `TripBehind` needs the car to drive and the trip meter to be reset afterwards.

### 04-gate-twin hint 3

A key turn or a trip reset must pass your `Safety`, whatever it does to `ignition` or `trip`. An odometer that changes in any step that is not a `Drive` step must fail it, even with the engine on. If you write the rule with your own `Drive`, a bug inside `Drive` passes it; the hidden checks look at `Drive` itself.

### 04-01 check your explanation

**A good answer:** "`Done` lets the timer take steps that change nothing, but only once the bell has rung. Those steps were already allowed by `[Next]_vars`, so `Spec` allows the same behaviors as before; what changes is that TLC no longer calls the finished state a deadlock. It relies on the guard: without it, a timer that jams before ringing would stutter too, and `MCEggTimer.cfg` shows TLC still catches that. TLC checked one model with `Start = 3`; it says nothing about how long a tick takes, or that the timer ever reaches zero in a real kitchen."

**A weak answer:** "I added `Done` so TLC stops complaining about a deadlock." It describes the symptom it silenced, not what `Done` means, and it would accept a `Done` that hides every deadlock.

### 04-02 check your explanation

**A good answer:** "`Mute` now leaves `hr` unchanged, so to the hour clock every mute is a stuttering step, whatever it does to the volume. The hour clock's spec constrains only `hr`; the volume is outside its subscript. TLC found that every step of the radio is an hour clock step or leaves `hr` alone, with all four actions firing and `LoudAtEleven` reached, in a model with `Loudest = 3`. It did not check that the hour ever advances, or anything about minutes."

**A weak answer:** "Mute was changing the hour, so I stopped it." It is true, but it does not say why changing the volume is allowed and changing `hr` is not, which is the point.

### 04-03 check your explanation

**A good answer:** "`ChannelRule` says the channel changes only by `ChannelUp` or `ChannelDown`; its subscript is `channel`, so power and volume steps are stuttering steps for it. It passes on the real television and on the one with a sleep timer, and fails on the three with firmware bugs, where the channel jumps without a channel button. It assumes the two channel buttons are the only legitimate way to change the channel; a 'last channel' button would need adding. TLC checked models with three and four channels. Because the rule is written with the spec's own `ChannelUp` and `ChannelDown`, a bug inside those actions would pass it, and it does not require that anyone ever presses a button."

**A weak answer:** "I wrote `[][ChannelUp \/ ChannelDown]_channel` and all five cfgs met their goals." It names the formula without explaining the subscript or what the course's televisions tested.

### 04-04 check your explanation

**A good answer:** "`TickSecond` moves only `sec`, and `TickHour` now waits for both other hands to reach 59 and resets `sec`. A second tick leaves `hr` and `min` alone, so it is a stuttering step for the subscripts of `HourSteps` and `MinuteSteps`, and adding a hand did not break them, for the same reason a minute tick is invisible to the hour clock. The guards matter: without `sec = 59` in `TickHour`, the hour could move early, which `MinuteOnTheMinute` catches and `HourSteps` alone would not, since each early move is still one hour forward. TLC explored one model starting at `12:00:00`; a step is one move of a hand, not a second of real time."

**A weak answer:** "I copied `TickMinute` and it passed." It does not say why the coarser properties still hold, or which check would catch a wrong guard.
