---
id: 03-05
title: TypeOK, and the check you didn't configure
minutes: 45
track: essentials
lab: none
recall: [03-04-a, 03-02-a, 01-03-a]
skills: [intent, evidence]
milestone: 2
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card on generated versus distinct states, one on why an invariant's trace stops at the bad state, and one from chapter 01 on why a behavior never ends. That last one matters today: a system that stops must still have a next state.

## COMMIT

Back to `specs/Thermostat.tla`, which you counted in 03-04. A room, a heater, and a controller that keeps the room within `Band = 2` degrees of `Target = 20`. The room warms one degree per step while the heater is on and cools one degree while it is off; the controller switches the heater at the edges of the band. The requirement is `Comfortable`: the temperature stays inside the band.

A teammate's copy, `specs/DriftingThermostat.tla`, has an off-by-one: the room can warm one degree past the top of the band. Its cfg lists a single invariant:

```cfg
INVARIANT TypeOK
```

```commit
id: a
kind: choice
prompt: DriftingThermostat.cfg names only INVARIANT TypeOK. The spec defines Comfortable, which is false once the room drifts. What does TLC report?
choice: x | A violation of Comfortable. | misc=property-not-configured
choice: y | No violation, so TLC has shown that this thermostat keeps the room comfortable. | misc=tlc-proved-it
choice: z | A violation of TypeOK, since the room is too warm. | misc=type-only-invariant
choice: w | No violation. | correct
feedback: x | TLC checks the invariants the cfg names, and only those. Comfortable is defined in the module, but defining a formula does not ask TLC to check it.
feedback: y | The verdict is right and the conclusion is not. TLC never looked at Comfortable here.
feedback: z | TypeOK here says only that temp is a natural number and heater is "on" or "off". A room one degree too warm is still a natural number. TypeOK describes the kind of value, not the requirement.
```

A second teammate's copy, `specs/StuckThermostat.tla`, makes TLC report a *deadlock*: a reachable state in which no `Next` step is possible, so only stuttering steps, which change nothing, remain. The teammate's fix was to add one line to the cfg:

```cfg
CHECK_DEADLOCK FALSE
```

```commit
id: b
kind: choice
prompt: With CHECK_DEADLOCK FALSE added, what does the run of StuckThermostat say?
choice: x | No violation, after fewer states than the working thermostat has. | correct
choice: y | Still a deadlock: the flag changes only how TLC prints it. | misc=deadlock-is-logic
choice: z | No violation, so the deadlock was a false alarm all along. | misc=deadlock-masked
feedback: y | Deadlock is not part of the spec's mathematics. It is a check TLC runs by default, and CHECK_DEADLOCK FALSE turns that check off. The stuck state is still there; TLC no longer looks for it.
feedback: z | Nothing in the spec changed. The thermostat still gets stuck; the run stopped asking. Look at the distinct count, and at which actions fired.
```

## LAB

The drifting thermostat, first with the teammate's cfg, then with the requirement named:

```sh
./tla check chapters/03-meet-tlc/specs/DriftingThermostat.cfg
./tla check chapters/03-meet-tlc/specs/DriftingThermostat.comfort.cfg
```

:::expected 03-meet-tlc/specs/DriftingThermostat.comfort

:::reveal a
With only `TypeOK` named, TLC finds no violation in {{fact 03-meet-tlc/specs/DriftingThermostat distinct}} distinct states. Name `Comfortable` as well and it is violated, with a trace of {{fact 03-meet-tlc/specs/DriftingThermostat.comfort trace_states}} states that ends one degree above the band.
:::

The stuck thermostat, before and after the teammate's fix:

```sh
./tla check chapters/03-meet-tlc/specs/StuckThermostat.cfg
./tla check chapters/03-meet-tlc/specs/StuckThermostat.masked.cfg
```

:::expected 03-meet-tlc/specs/StuckThermostat

:::reveal b
Before the fix, TLC reports a deadlock after a trace of {{fact 03-meet-tlc/specs/StuckThermostat trace_states}} states: the room cools to the bottom of the band, and nothing can happen next. After it, no violation, in {{fact 03-meet-tlc/specs/StuckThermostat.masked distinct}} distinct states. The working thermostat has {{fact 03-meet-tlc/specs/Thermostat distinct}}. The line `expected outcome met: coverage-gap SwitchOn` says the cfg's author expected `SwitchOn` never to fire, and it did not. Read the spec and you can see that `Warm` and `SwitchOff` cannot fire either: both need the heater on.
:::

## REASON

If you expected a `Comfortable` violation, you assumed TLC checks what the spec defines. It checks what the cfg names, plus a few things it always checks. Here is the whole picture in three rows:

| When | What TLC checks |
|---|---|
| Always, with no cfg line | every `ASSUME` (03-01); deadlock, unless the cfg says `CHECK_DEADLOCK FALSE`; and every expression it evaluates, stopping with an error on one it cannot evaluate |
| Only if the cfg names it | each `INVARIANT` and each `PROPERTY` |
| Never | everything else the module defines, however important its name sounds |

The gap between the second row and the third has a name in this course: the check you didn't configure. The requirement exists in the module, and nobody asked TLC to check it.

Start with `TypeOK`:

```tla
TypeOK ==
    /\ temp \in Nat
    /\ heater \in {"on", "off"}
```

TLA+ has no types (lesson 05-05 comes back to what that means). `TypeOK` is an ordinary invariant that says what kind of value each variable holds, and the course always lists it first. It earns its place by catching a whole family of slips early: a misspelt string, a counter that goes negative, a variable set to the wrong kind of thing. TLC reports the violation in the state where the bad value first appears, not later, where it finally breaks something. In the Warm-up exercise, a teammate's thermostat deadlocks after a trace of {{fact 03-meet-tlc/exercises/05-ex1-type-the-thermostat/Thermostat trace_states}} states. With `TypeOK` written, TLC stops after {{fact solutions/03-meet-tlc/exercises/05-ex1-type-the-thermostat/Thermostat trace_states}}, on the step that wrote the bad value, and the steps in between are the bug travelling.

What `TypeOK` does not do is state the requirement. "The room stays comfortable" needs its own invariant, and that invariant needs its own `INVARIANT` line.

:::fold Write something before opening: StuckThermostat's run with CHECK_DEADLOCK FALSE explored fewer states than the working thermostat. Where did the others go?
They were never reached. The room cools to the bottom of the band and stops, because `SwitchOn` waits for a temperature that `Cool` never allows. With deadlock checking off, TLC treats that dead end as fine, so the run "passes" having seen only the cooling half of the system.
:::

:::tlc src=chapters/03-meet-tlc/specs/StuckThermostat.cfg
By default TLC reports a deadlock when it reaches a state with no `Next` successor: only stuttering is left. `CHECK_DEADLOCK FALSE` in the cfg turns that check off. The course never passes the command-line switch for the same purpose: when deadlock checking is off, the cfg says so, with a comment explaining why stopping is intended.
:::

Stopping can be intended. A batch job that has processed its last item has nothing left to do, and a spec of it should say so. Then turning the check off is honest, and the comment says why. It is also blunt: the flag silences every dead end, not only the intended one, so a batch job that also stalls halfway would pass. A sharper fix keeps the check on and adds a disjunct to `Next` that lets the finished state stutter, such as `Done == finished /\ UNCHANGED vars`. The teammate's comment would have to say "TLC kept complaining", which is not a reason.

When a run surprises you, the standard module `TLC` has debugging aids. The course keeps them in a wrapper, `specs/MCThermostat.tla`, so the model itself stays clean:

```tla
Shallow == TLCGet("level") < 4
```

Evaluated in an invariant, `TLCGet("level")` is the number of states on the path from an initial state to the current one, counting both ends, so an initial state is at level 1. (While TLC evaluates `Init` itself, it is zero.) `specs/MCThermostat.cfg` checks `Shallow` as an invariant.

:::fold Write something before opening: where does Shallow stop TLC, and what will the trace show?
At the first state four levels deep, which is three steps from the start. Like any violated invariant, it comes with the path to that state, so you see what the system does in its first few steps without reading the raw log:

{{output 03-meet-tlc/specs/MCThermostat}}
:::

Two more aids sit in the same wrapper. `ShowState`, built on `PrintT`, prints each distinct state once, when TLC first checks it, and never fails (`MCThermostat.print.cfg`). `AlarmBelowTarget`, built on `Assert`, stops TLC with an *error* quoting its message when its condition is false (`MCThermostat.assert.cfg`). `./tla`'s summary never shows the printed states. For the failed `Assert` it shows TLC's one-line error, which names the invariant but not your message, then the verdict (which repeats the message only because the cfg's `@expect` quotes it) and the trace. The printed states, and TLC's full report with the message, are in the raw log whose path it prints. `CONCEPTS.md` sums up all three.

:::fold Write something before opening: the working Thermostat passes with Comfortable named. Can you now say the thermostat is correct?
No. You can say: TLC found no violation of `TypeOK` or `Comfortable` in the model with `Target = 20` and `Band = 2`, in which every action fired and both witnesses were reached. That sentence is longer, and every word of it is true.
:::

:::tlc src=chapters/03-meet-tlc/specs/Thermostat.cfg
TLC does not establish that a spec is correct. A model check is an exhaustive search of one finite model: these constants, this cfg. "Comfortable holds" for `Band = 2` says nothing about `Band = 7` unless you check that model too, and nothing about a property the cfg does not name.
:::

:::did-not-show
TLC checked the invariants each cfg names, in one model per cfg, with `Target = 20` and `Band = 2`. It did not check properties the module defines but the cfg omits, or deadlock where a cfg turns that off. It did not model time, heat flow, sensor noise, or a relay that sticks.
:::

## IN YOUR EDITOR

The specs are in `chapters/03-meet-tlc/specs/`. Check this lesson's exercises with:

```sh
./tla check 03-05
```

The working thermostat, with both invariants, every action, and both witnesses:

{{output 03-meet-tlc/specs/Thermostat}}

When a run surprises you, reach for the cheapest aid first. Read the trace, all of it, with `./tla trace --full`. If a value looks wrong, check that `TypeOK` would have caught it, and tighten `TypeOK` if not. If you cannot tell what the system does at all, stop it early with a `TLCGet("level")` invariant and read the first few steps. Use `PrintT` last: it prints in the order TLC explores, which is rarely the order you think in.

Before you trust any pass in this course, ask the three questions of this chapter. Did the cfg name the requirement? Did every action fire, and was every witness reached? And if deadlock checking is off, does the comment give a reason that is about the system rather than about TLC?

## PRACTICE

**Warm-up.** A teammate's thermostat deadlocks and they cannot see why. Write `TypeOK`, and TLC points at the real cause.

**Core.** A teammate's cfg forgot the requirement, and their spec has a bug that the requirement would catch. Configure the check, then fix the spec.

**Stretch.** A microwave oven, from a blank skeleton, including the cfg.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 03-05, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "03-05 check your explanation" in `HINTS.md`.

## YOUR SYSTEM

Milestone 2: variables, `TypeOK` and one invariant, checked by TLC.

If you have not yet set up your own-system folder, run `./tla my-system init`. It copies `my-system-template/` to `my-system/`, which Git ignores. Keep that work in a private repository; never in a public fork. Strip identifiers from anything you share, and do not paste proprietary designs, customer data or credentials into a third-party AI tool without your organisation's approval.

1. In `my-system/`, write a module for the system you described at milestone 1. Give it two or three `VARIABLES`, no more. Pick the ones a bug would show up in.
2. Write `TypeOK`, then one invariant that states something your system must never do, in the words of your own requirement.
3. Write `Init`, two or three named actions and `Next`, then a cfg with small constants, `INVARIANT TypeOK`, your invariant, and the header lines `@expect`, `@witness` and `@coverage`.
4. Run `./tla check my-system/<YourModule>.cfg`. Before you trust a pass, break the invariant on purpose once, and name one witness.

Tick milestone 2 in `my-system/MILESTONES.md` when the check passes with a witness reached.

## CARDS

```card
id: 03-05-a
q: The cfg names only INVARIANT TypeOK, and TLC finds no violation. May you say the thermostat keeps the room comfortable?
a: No, for two reasons. TLC never checked Comfortable, because the cfg did not name it. And even a cfg that names it gives "no violation found in this model": one finite model, not a proof.
```

```card
id: 03-05-b
q: What does CHECK_DEADLOCK FALSE change about the system?
a: Nothing. It turns off TLC's deadlock report; any stuck state is still there.
```
