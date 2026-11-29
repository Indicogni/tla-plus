<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Contract: the job queue with leases

Fill this file in place. It is what you would hand an implementer, human or agent, together with `JobQueue.tla`, `JobQueueProps.tla` and `MCJobQueueTrace.tla`. Lesson 14-05 explains each section, and `chapters/14-specs-meet-code/specs/CONTRACT.md` is a filled-in example for another system. Write for a reader who has never seen your spec and will do exactly what this file says, no more.

## What the service does

Three to six sentences: receive, ack, nack, the visibility timer, the dead-letter queue, and what goes wrong around them (crashes, slow handlers, late answers) that the implementation must survive.

## Files and owners

| File | What it is | Who may change it |
|---|---|---|
| | | |

Say what happens to a pull request that changes an implementation and a check together.

## Interface

One row per operation, including the timer.

| Operation | Granted when (the guard in `JobQueue.tla`) | Effect when granted | Effect when refused |
|---|---|---|---|
| `receive(w)` | | | |
| `ack(w, job, n)` | | | |
| `nack(w, job, n)` | | | |
| the timer fires for `job` | | | |

Where a comment and a formula disagree, which one is the contract?

## Properties

One line per property in `JobQueueProps.tla`: its name and the owner's sentence.

## Assumptions about the environment

What the implementation may rely on (the fairness in your `Spec`, as real mechanisms) and what it may not (crashes, slow handlers, retries by clients).

## Logging plan

| Event | Record | Written by |
|---|---|---|
| | | |

When is each record written: before, after, or at the moment the decision is made?

## Acceptance

The numbered checks a build must pass, who runs them, and what an accepted log does and does not cover.

## Out of scope

What this contract does not cover. A change to any of it is a change to the contract.
