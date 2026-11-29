<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Contract: <system>

What an implementation must do, and how anyone, human or agent, can tell whether it does. Write it for an implementer who has never seen your spec and will build exactly what this file says.

## What the system does

A paragraph in plain words: the actors, the requests, and the sentence the owner signs.

## Files and owners

| File | What it is | Who may change it |
|---|---|---|
| `<System>.tla` | the spec: every behavior the system may have | the owner |
| `<System>Props.tla` | the properties and witnesses | the owner |
| `*.cfg`, `MC*.tla` | the checks: what is checked, with which constants, which witnesses | the owner |
| `CONTRACT.md` | this file | the owner |
| the code | an implementation | the implementer |

A change to a row other than the last needs the owner's review on its own, even when it arrives inside an implementer's pull request.

## Interface

| Request or event | Allowed when (the guard in `<System>.tla`) | Effect | Spec action |
|---|---|---|---|
| | | | |

Where a comment in the spec and a formula disagree, the formula is the contract.

## Properties the implementation must keep

One line each, pointing at `<System>Props.tla`.

## What the implementation may assume, and what it must provide

| The spec assumes | So the implementation must |
|---|---|
| an action is atomic | do it in one atomic statement (a conditional `UPDATE`, a compare-and-set), or in one transaction that a unique key or the isolation level stops from interleaving with another; say which. At `READ COMMITTED`, a common default, one transaction does not make a read, a check and a write atomic |
| a fairness assumption | provide the mechanism (a timer, a retry, a scheduler) |

## Acceptance

A build is accepted when all of these pass:

1. The safety and liveness cfgs, unchanged, with every action firing and every witness reached.
2. The tests derived from counterexamples. Name each one and the trace it came from.
3. Anything else: a review, a load test.

Acceptance covers what ran. Say what it does not cover.

## Out of scope

What the contract does not promise. A change to any of it is a change to the contract.
