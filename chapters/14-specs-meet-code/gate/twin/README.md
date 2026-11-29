<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 14-gate-twin · The garage controller

**Tier:** twin. **Time:** about 60 minutes. Graded by `./tla check --gate 14 --twin`. No AI for this one: write the TraceSpec, the property and the answer yourself.

## The requirement

A parking garage has two levels, `1` and `2`, with `Cap` spaces each (`Cap = 3`, supplied). It opens empty. The controller at each entrance logs one JSON line for each car movement it allows:

| Line | Meaning |
|---|---|
| `{"kind":"arrive","level":1,"free":2}` | a car parked on the level; `free` is the number of free spaces there afterwards |
| `{"kind":"leave","level":2,"free":3}` | a car left the level; `free` is the number of free spaces there afterwards |
| `{"kind":"shift","src":1,"dst":2,"free":1}` | an attendant moved one car from level `src` to level `dst`; `free` is the number of free spaces on `dst` afterwards |

The operator's contract says that a car may be parked on a level, by arriving or by a shift, only where a space is free, and may leave a level, by leaving or by a shift, only where a car is parked. The controller decides how many spaces are free, and logs it; whether it decided correctly is what the replay is for.

Two entrances' logs are in `logs/east.ndjson` and `logs/west.ndjson`. The skeleton already holds both as `TraceEast` and `TraceWest`. `Trace` is the east log; a cfg can switch it with `CONSTANT Trace <- TraceWest`.

Write `TypeOK`, `Init` and the three matchers in `GarageTrace.tla`, so that each step matches the next line under the contract and checks what the controller logged. Write the cfg. In `GarageTraceProps.tla`, write the operator's rule as `Safety`: **no level ever holds more cars than it has spaces.** Then decide which of the two logs diverges, and at which entry (the k-th record; the file's first line is a comment, not a record), and write the answer as `Divergence`.

## Required interface

| Item | Value |
|---|---|
| Module | `GarageTrace` (in `GarageTrace.tla`) |
| CONSTANTS | none; `Levels`, `Cap`, `TraceEast`, `TraceWest` and `Trace` are supplied definitions |
| VARIABLES | `cars` (cars parked on each level), `l` (lines matched so far) |
| Supplied | `vars`, `Entry`, `Next`, `Spec`, the witness `Accepted` |
| You write | `TypeOK`, `Init`, and the matchers `Arrive`, `Leave`, `Shift` (no parameters) |
| Cfg (`GarageTrace.cfg`) | checks the east log, must pass with every action firing and `Accepted` reached |
| Properties (`GarageTraceProps.tla`) | `Safety`, a state predicate; `Divergence`, a pair `<<"east" or "west", entry>>` |

## What the grader checks

1. Every name in the table exists.
2. Your own cfg passes on the east log, with every action firing and `Accepted` reached.
3. Hidden checks hold on your spec replaying the log that diverges: the replay stops at the right entry, no level is ever over capacity, and `Divergence` names the right log and line. During that replay the grader also tries each of your matchers on steps of its own choosing, each one a step the contract forbids or a step whose `free` disagrees with the spec, and your matcher must refuse every one. It also evaluates your `Safety` at states that break the rule, one for each level.
4. Every matcher fires under the hidden checks.
5. The hidden witness is reached: the replay gets as far as the entry before the divergence.
6. Your `Safety` holds on the reference TraceSpec, and is violated by every hand mutant, each a TraceSpec that checks the contract wrongly. A mutant that survives is named, with the lesson to revisit.

A failed hidden check is named, with the lesson to revisit. The grader does not show the steps it tried.

Run it from the repository root:

```sh
./tla check --gate 14 --twin
```

Hints: `HINTS.md`, under "14-gate-twin hint 1" to "hint 3". A pass with hint 3 open counts as "passed with help".
