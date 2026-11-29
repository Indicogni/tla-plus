<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
<!-- lint-allow: number reason=the chapter number in the title, not a count -->
# Builder task answers: 01 · States, steps, behaviors

Reference answers for the builder tasks in chapter 01's lessons. Each lesson also has its answer in a fold right after the task; this file gives the full builder tables, so you can compare yours line by line. Read an answer only after you have tried the task.

Every finished model here has a TLA+ copy in `chapters/01-states-steps-behaviors/specs/`, and TLC's count for it is in that lesson. `./tla check 01-0N` runs them. The builder does not cross-check models you type yourself, so compare your count with TLC's.

Notation: a condition or an update is written the way the builder takes it. "unchanged" means the variable keeps its value. To save space, a row may leave out variables the action keeps unchanged; in the builder, set each of them to "unchanged", because a variable an action does not mention can take any value.

## 01-01 Core: a dial lock with a code button

Add three variables and one action to the shipped `DialLock` model, and change Open's condition:

| Variable | Values | Start |
|---|---|---|
| `ka` | 0..2 | 2 |
| `kb` | 0..2 | 0 |
| `kc` | 0..2 | 1 |

| Action | Condition | Update |
|---|---|---|
| TurnA, TurnB, TurnC | as shipped | as shipped, and `ka`, `kb`, `kc` unchanged |
| Open | `shackle = "closed" /\ a = ka /\ b = kb /\ c = kc` | `shackle' = "open"`, everything else unchanged |
| Close | as shipped | as shipped, and `ka`, `kb`, `kc` unchanged |
| SetCode | `shackle = "open"` | `ka' = a`, `kb' = b`, `kc' = c`, wheels and `shackle` unchanged |

TLA+ copy: `specs/RecodableDialLock.tla` checked with `specs/RecodableDialLock.cfg`. Every combination of wheels, code and shackle is reachable. A SetCode allowed while closed, or an Open still comparing with `2-0-1`, reaches every combination too, so the count cannot catch those; the lesson's fold says which steps to check. Its witness `NewCodeLocked` (closed again with a code other than `2-0-1`) needs an Open, a turn while open, a SetCode and a Close.

## 01-02 Core: unjam the tiny lock

Delete the condition from both turns; everything else stays as shipped in `TinyLock`:

| Action | Condition | Update |
|---|---|---|
| TurnA | `TRUE` | `a' = (a + 1) % 2` |
| TurnB | `TRUE` | `b' = (b + 1) % 2` |

TLA+ copy: `specs/LooseTinyLock.tla`. All combinations become reachable, and the graph gains rows because the farthest state, open at `0-1`, needs an Open followed by two turns.

## 01-03 Core: a Cancel button

Add `"cancelled"` to the values of `status`, and one action:

| Action | Condition | Update |
|---|---|---|
| Cancel | `status = "queued" \/ status = "jammed"` | `status' = "cancelled"` |

The finished graph's arrows, one per step out of each state:

| From | Arrows out |
|---|---|
| queued | Start to printing, Cancel to cancelled |
| printing | Finish to done, Jam to jammed |
| jammed | Clear to queued, Cancel to cancelled |
| done | none |
| cancelled | none |

TLA+ copy: `specs/CancellablePrintJob.tla`; its "generated" count is the start plus one per arrow. A Cancel that leaves only from queued, or also from printing, reaches the same states with a different number of arrows; one that leaves from queued and printing instead has the same number, so compare the table above row by row. Done and cancelled have no arrow out. A job can still jam forever: Cancel is allowed, never required.

## 01-04 Lab: finish the traffic light

The shipped `TrafficLightStarter` has Go and Slow. Add:

| Action | Condition | Update |
|---|---|---|
| Stop | `light = "yellow"` | `light' = "red"`, `walk` unchanged |
| Walk | `light = "red" /\ walk = FALSE` | `walk' = TRUE`, `light` unchanged |
| EndWalk | `walk = TRUE` | `walk' = FALSE`, `light` unchanged |

The finished model is the same as `labs/models/state-graph/TrafficLight.json`. TLA+ copy: `specs/TrafficLight.tla`.

The first question's behaviors, judged mesh by mesh:

| Behavior | Verdict | Where it breaks |
|---|---|---|
| `red/off`, `red/on`, `green/on`, … | not allowed | `red/on` to `green/on`: Go needs walk off |
| `red/on`, `red/off`, … | not allowed | the first state: the light starts at `red/off` |
| `red/off`, `green/off`, `yellow/off`, `green/off`, … | not allowed | `yellow/off` to `green/off`: no action does it |
| `red/off`, `red/on`, `red/off`, `green/off`, `yellow/off`, and round again | allowed | nowhere |

## 01-04 Core: the careless light

Change Go's condition from `light = "red" /\ walk = FALSE` to `light = "red"`. TLA+ copy: `specs/CarelessTrafficLight.tla`. Every combination becomes reachable. The shortest path from the start to a state with cars on green while walk is on is `red/off`, `red/on`, `green/on`: Walk, then Go, the beginning of a dangerous behavior. TLC's witness for that state, `WalkOnGreen`, is reached by a trace of the same length. Deleting Walk's `light = "red"` instead (`specs/WalkAnyLight.tla`) reaches the same states with one more arrow, Walk out of `green/off` and `yellow/off` in place of Go out of `red/on`, so compare arrow counts, not only state counts.

Both conditions keep cars and walkers apart. `specs/TrafficLight.safe.cfg` checks `NoWalkOnGreen` on the finished light and passes; `specs/CarelessTrafficLight.unsafe.cfg` and `specs/WalkAnyLight.unsafe.cfg` check it on the two broken lights, and each reports a violation.

## 01-04 Stretch: the dial lock from nothing

| Variable | Values | Start |
|---|---|---|
| `a`, `b`, `c` | 0..2 | 0 |
| `shackle` | `"closed"`, `"open"` | `"closed"` |

| Action | Condition | Update |
|---|---|---|
| TurnA | `TRUE` | `a' = (a + 1) % 3` |
| TurnB | `TRUE` | `b' = (b + 1) % 3` |
| TurnC | `TRUE` | `c' = (c + 1) % 3` |
| Open | `shackle = "closed" /\ a = 2 /\ b = 0 /\ c = 1` | `shackle' = "open"` |
| Close | `shackle = "open"` | `shackle' = "closed"` |

This is the shipped `labs/models/state-graph/DialLock.json`. The behavior `000c`, `100c`, `200c`, `201c`, `201o`, `202o`, `202c`, `202o`, … is not allowed. It starts at the start, and its first six steps are TurnA, TurnA, TurnC, Open, TurnC and Close, but the step from `202c` to `202o` fails the second mesh: Open's condition requires the wheels at `2-0-1`.
