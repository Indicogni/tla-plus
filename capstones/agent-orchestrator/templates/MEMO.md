<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Memo: the agent orchestrator

Template, written by the course. Copy it to `capstones/agent-orchestrator/MEMO.md` and fill it in. One page. Your reader is a sceptical teammate who thinks the pipeline's integration tests were enough. Write to convince them of what is true, and not one word more.

## What we checked, in one paragraph

The constants, the properties, and the long, true sentence for each pass.

## The bug a test would have missed

One counterexample or rejected log, told as a story in a few lines: what happened, in which order, and which requirement broke.

## My predictions (README, "Predict, then the TraceSpec")

Written before any trace cfg was run. For `orch_b-seed4` and each agent log: the verdict you expected and the first record you expected your spec to refuse. Leave this section as you first wrote it, and say below where you were wrong.

## The two implementations

For each committed log: the verdict, the record where it was decided, what it means for the code, and how it compares with your prediction.

## The AI handoff

- What the spec caught, and at which record.
- What is wrong with the code that no committed log shows, and why trace validation could not show it.
- What the agent asked us to change, the counterexample you got when you made that change in a copy, and whether we should.
- What we would tighten in `CONTRACT.md`.

## What this does not buy us

The limits, honestly: bounds, assumptions about the deploy tool, runs that never happened.

## Back home

For you, not for the teammate; it does not count toward the page. Name one feature flag, configuration switch or "small addition" in your own system (your `my-system/` work, or an agent pipeline you run) that trace validation could not see, because no logged run exercises it. Say which line of a contract would close it.
