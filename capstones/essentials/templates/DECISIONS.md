<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Decisions: <system>

Every choice that limits what the checks mean. A reader should be able to tell, from this file alone, what TLC did and did not cover.

## Abstractions

| What I left out or simplified | Why it is safe to leave out | What bug it could hide |
|---|---|---|
| | | |

## Bounds

| Constant | Value in the cfg | Why it is big enough |
|---|---|---|
| | | |

## The environment

| Misbehaviour | How the model allows it (action, or the shape of a variable) |
|---|---|
| | |

## Fairness

| Assumption | The real mechanism behind it | What breaks if that mechanism fails | The cfg that fails without it |
|---|---|---|---|
| | | | |

## Constraints

Any `CONSTRAINT` in a cfg: what states it removes, the bug it could hide, and the witnesses rerun under it. None is the safe default. A constraint can hide bugs: TLC still checks invariants and witnesses in a state that breaks it, but explores nothing beyond that state, so a witness that names only the first removed state is still "reached".

| Constraint (cfg) | What states it removes | What bug it could hide | Witnesses rerun under it |
|---|---|---|---|
| none | | | |

## Deadlock

Is deadlock checking on? If it is off, give the reason about the system, and name the real deadlock the switch would also hide.

## What is not verified

- 
- Refinement, symmetry and validation of real code: outside the essentials track.
