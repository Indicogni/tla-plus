<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Decisions about the sharded-store model

Every choice that limits what your checks mean. A reader should be able to tell, from this file alone, what TLC did and did not cover.

## Abstractions

| What I left out or simplified | Why | What bug it could hide |
|---|---|---|
| | | |

## Bounds

| Constant | Value in the cfgs | Why it is big enough |
|---|---|---|
| | | |

## Fairness

| Condition in `Spec` | The real mechanism that justifies it |
|---|---|
| | |

For each condition, say whether `Liveness` would still hold if `MaxMoves` were gone and the controller could move a key forever.

## Symmetry

Which permutations, and why they map behaviors of your spec to behaviors of your spec. Why the symmetry cfg has no `PROPERTY`.

## What is not verified

-
