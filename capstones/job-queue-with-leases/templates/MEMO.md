<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Memo: the job queue with leases

Fill this file in place. One page, at most about 600 words. The reader is a sceptical teammate who has not read the spec and will not run TLC. Every claim points at a file or a command they could run if they doubted you.

**To:** a sceptical teammate. **About:** what the job queue model tells us, and what it does not.

## The claim

Two or three sentences: what was checked, on which model, the one-line result. Never "TLC proved".

## What the model found

The bugs or design questions the checks turned up while you built the spec. One short paragraph each: what the counterexample showed, in the queue's own words, and what changed.

## The two implementations

Which one is wrong, at which record of which log, and which line of Python causes it. Then why the other one is not thereby right.

## The handoff

You handed `CONTRACT.md` to a coding agent. Its output is in `impl/agent-handoff/`.

1. **What the spec caught.** The drift, how it showed up (the verdict, the first divergence), and the line of the agent's code behind it.
2. **What it could not catch.** Something the agent's code, or any implementation, could get wrong that every check here would still accept. Name the reason: abstracted time, a run not logged, a variable not logged.
3. **What I would tighten in the contract.** The agent was given `impl/agent-handoff/GIVEN-CONTRACT.md`. Did its code break that contract, or slip through a gap in it? Then name concrete changes: a property, a record in the logging plan, an acceptance rule, a stated assumption.
4. **What the agent's message claimed, and what you checked yourself.** Including its suggested change to `Holds`: what happened when you tried it.

## What I am asking you to believe, and what not

End with the single most likely way this queue fails in production that the model cannot see.
