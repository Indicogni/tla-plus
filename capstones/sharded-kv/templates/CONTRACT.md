<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Contract: the sharded store

The document you hand to an implementer, human or agent. Chapter 14's `specs/CONTRACT.md` shows the shape; this one is yours. Write it, including the drift section, before you open `impl/agent-handoff/`, and commit it. Revise it after the handoff, and list the revisions at the end.

## What the service does

In a paragraph: keys, owners, moves, and what a client may rely on.

## Files and owners

| File | What it is | Who may change it |
|---|---|---|
| | | |

## Interface

| Request or event | Carried out when (the formula in `ShardedKV.tla`) | Effect |
|---|---|---|
| | | |

## Properties

The owner's requirements, in words, each pointing at its formula in `ShardedKVProps.tla`.

## Logging plan

The log format in `BRIEF.md` is fixed, because the implementations already write it. Say when each line is written, and what the implementation must not do without logging it.

## Acceptance

The commands CI runs, and what each must print. Say which seeds and which faults acceptance must include, and what an accepted log does not cover.

## Model bounds are not product limits

Say what each constant in your cfgs means for the product, if anything.

## Out of scope

## Where I expect an implementer to drift

Written before the handoff. Name the two or three places where an implementer who follows this contract to the letter could still build something the owner would call wrong, and for each, whether trace validation would see it.

## Changes after the handoff

Written after the handoff. Each change, the drift it closes, and whether you predicted that drift above.
