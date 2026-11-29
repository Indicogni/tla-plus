<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Memo: <your system>

Copy this file to `my-system/MEMO.md`. One page: at most about 600 words. The reader is a sceptical teammate who has not read the spec and will not run TLC. Every claim points at a file or a command they could run if they doubted you. `capstones/your-system/example/MEMO.md` is a filled-in example.

**To:** a sceptical teammate. **About:** what the model of <your system> tells us, and what it does not.

## The claim

Two or three sentences: what was checked, on which model, and the one-line result. Use the claim sentences from `DECISIONS.md`, shortened, never "TLC proved".

## What the model found

The bugs or design questions the checks turned up while you built it. One short paragraph each: what the counterexample showed, in the system's own words, and what changed.

## The handoff

You handed `CONTRACT.md` to an implementer. Answer three questions:

1. **What the spec caught.** Which drift from the contract trace validation or a property found, and how it showed up (the verdict, the first divergence).
2. **What it could not catch.** What an implementation could get wrong that every check here would still accept. Name the reason: a fault not modelled, a run not logged, a variable not logged.
3. **What I would tighten in the contract.** Concrete changes: a new record in the logging plan, a stated assumption, a fault added to the spec, a property.

## What I am asking you to believe, and what not

Start with one row per method you used, copied from the evidence table in lesson 12-06 ([`chapters/12-state-space-and-evidence/lessons/06-choosing-your-evidence.md`](../../../chapters/12-state-space-and-evidence/lessons/06-choosing-your-evidence.md), also on the course's reference page), with the bound filled in for your system:

| Method | What it covered here | Bound it leaves |
|---|---|---|
| TLC BFS | every reachable state of `<the model and its constants>` | `<constants, constraints, symmetry>` |
| Trace validation | `<which logs, from which runs>` | `<the runs and logged variables observed>` |

Then say what you would bet on, and what you would not. Keep the design and the build apart: what the model says about the design is not evidence about a build until the build passes acceptance. End with the single most likely way this system fails in production that the model cannot see: a failure no check here would turn red, not one a check already caught.
