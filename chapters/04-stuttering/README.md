---
chapter: 04
title: Stuttering and the shape of a spec
part: I
skills: [intent, abstraction]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 04 · Stuttering and the shape of a spec

A clock with only an hour hand moves on one hour at a time. Now add a minute hand. Between one hour and the next, the minute hand moves on its own fifty-nine times, and the hour hand moves only with the sixtieth. Is the new clock still a valid hour clock?

Your intuition says yes. A careless formula says no. This chapter is about the piece of syntax that makes your intuition right: the subscript in `[][Next]_vars`. You take the shape of every spec apart, meet the steps that change nothing, find out what "nothing" means, and check one spec's behaviors as the shadow of another's, an idea chapter 11 calls refinement.

The goals: read `Init /\ [][Next]_vars` symbol by symbol, use `[A]_v` and `<<A>>_v`, say what a stuttering step leaves unchanged, write action properties with the right subscript, and check one spec as a property of another.

## Before you start

- Chapter 03: SANY, the cfg, invariants, witnesses and coverage.
- Chapter 02: primes, `UNCHANGED`, and what an action says about a variable it does not mention.
- Time: the chapter page shows the estimate, generated from the lessons.

## Lessons

04-01 and 04-02 are on the essentials track.

| ID | Lesson | What you do |
|---|---|---|
| 04-01 | The shape of every spec | Unpack `[Next]_vars` and `<<A>>_v`; TLA versus TLA+ |
| 04-02 | Stuttering steps | Ask whether a stopped clock and a minute clock are hour clocks |
| 04-03 | Why the subscript | `[]Next` rejected; an action property with the wrong subscript |
| 04-04 | The frame-rate test and the shadow | What no formula can say; a clock whose shadow is not an hour clock |

Each lesson has a Warm-up and a Core exercise in `exercises/`; 04-03 adds a Stretch, a drawbridge.

## What else is here

- `specs/`: `HourClock`, `HourMinuteClock`, and one small module per way a clock can surprise you.
- `review/` (`04-review`): a teammate's scoreboard, and a rule that was written down but never checked.
- `ai/1-stops-the-clock/` (`04-ai1`): an AI's argument that its wall clock's hours display behaves like an hour clock.
- `gate/` (`04-gate`): a stopwatch with laps; `gate/twin/` (`04-gate-twin`): an odometer with a trip meter. The skeletons supply the variables, `TypeOK`, `Init` and the action names.

## Run it

From the repository root:

```sh
./tla check 04-01
./tla check 04-review
./tla check --gate 04
```

## Skills

`intent` (stating intent as properties), `abstraction` (choosing what a spec is about, and what it leaves alone).

## Elsewhere

- Web version: https://indicogni.com/learn/tla-plus/04-stuttering/
- Recaps: `CONCEPTS.md`. Hints and explanation checks: `HINTS.md`. Predictions without answers: `PREDICT.md`.
- Solutions: `solutions/chapters/04-stuttering/`, including the gate references and their mutants.
- Further reading and credit: the hour clock, with its spec `HourClock` and its variable `hr`, is the first example in Leslie Lamport's *Specifying Systems*. The chapter's argument for stuttering, that an hour-minute clock should still count as an hour clock, and its picture of a behavior as a film in which a faster camera adds frames that change nothing, are also Lamport's, from his page ["Stuttering Steps"](https://lamport.azurewebsites.net/tla/stuttering.html). The other clocks in this chapter (the glued, travel and radio clocks among them), their failure modes and the exercises are the course's own.
