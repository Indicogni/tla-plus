<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Decisions: the agent orchestrator

Template, written by the course. Copy it to `capstones/agent-orchestrator/DECISIONS.md` and fill it in. The grader checks your spec; this file is where you say what the spec is a spec of, and what the checks did not cover.

## Abstractions

Each thing the real pipeline has that the model leaves out or merges, and why leaving it out cannot hide a violation of a requirement. At least: the code the workers write, time and deadlines, the reply to a deploy call, the approver's identity, and how keys are really made.

| Left out or merged | Why it is safe | What would make it unsafe |
|---|---|---|
| | | |

## Bounds

The constants you checked with, and for each requirement the smallest scenario that could violate it. Show that the scenario fits in your bounds. "It passed quickly" is not a reason.

| Constant | Value | Big enough because |
|---|---|---|
| `Tasks` | | |
| `Workers` | | |
| `Budget` | | |
| `MaxCrashes` | | |

## Symmetry

Which set you declared symmetric, why the spec cannot tell its members apart, and why you did not use symmetry for liveness.

## Refinement

What your mapping `Ref` sends each `GateRef` variable to, and the step of `GateRef` each of your actions implements (or "stutters").

## Not verified

Everything a reader might assume you checked and you did not. Include the deploy tool's real behaviour, runs that were never logged, and anything about the agents' judgement.
