<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Decisions about <your system>'s model

Copy this file over `my-system/DECISIONS.md` and carry across what you wrote at milestones 4 and 6. A reader should be able to tell, from this file alone, what TLC did and did not cover. The worked example, `capstones/your-system/example/DECISIONS.md`, is filled in.

## Abstractions

Every detail of the real system you left out or simplified. Atomic steps belong here too: if one action stands for several things the code does, name the mechanism (a transaction, a lock, a single write) that makes them happen together.

| What I left out or simplified | Why | What bug it could hide |
|---|---|---|
| | | |

## The environment

Which faults the model includes and which it leaves out. For each channel, a set, a bag or a queue, and why. For each component with state, whether it can crash and what survives.

| Fault | In the model? | If not, why not, and what bug it could hide |
|---|---|---|
| | | |

## Bounds

| Constant | Value in the cfgs | Value in production | Why the small value is big enough |
|---|---|---|---|
| | | | |

## Fairness

One row per fairness conjunct. If you used `SF`, say why `WF` was not enough, and point at the cfg that shows `WF` failing.

| Conjunct | The sentence it stands for | The mechanism that makes it true | What would break it |
|---|---|---|---|
| | | | |

## Symmetry

Which constants are interchangeable, and the argument: no action, property or witness names one of them, orders them or picks one with `CHOOSE`. Say which cfgs use `SYMMETRY` and confirm that none of them checks liveness.

## The refinement

The abstract spec, the mapping in one sentence per abstract variable, and whether it needed a history variable.

## Claims

One sentence per passing cfg, in the form of lesson 12-04: the property, the model and its constants, the reductions (symmetry, constraints), the fairness, the witnesses reached, and what was not checked. Never "TLC proved".

- 

## What is not verified

Everything the checks above do not cover, including what trace validation could not see: runs nobody logged, and whether the logger records what the code did when it did it. Be specific: "the code" is not an answer; "what happens when the dedup table and the bookings are in different databases" is.

- 

## Counterexamples I read

Every failure you met while building, and what it was: a bug in the design, a wrong mapping, or a wrong statement of intent (lesson 11-04). One line each.

| Check | What failed | Design, mapping or intent? | What I changed |
|---|---|---|---|
| | | | |
