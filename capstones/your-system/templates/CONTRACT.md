<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Contract: <your system>

Copy this file to `my-system/CONTRACT.md`. It is what you hand to an implementer, human or agent, together with the spec, the properties and the TraceSpec. Lesson 14-05 explains each section; `chapters/14-specs-meet-code/specs/CONTRACT.md` and `capstones/your-system/example/CONTRACT.md` are filled-in examples. Write it for a reader who has never seen your spec and will do exactly what it says, no more.

## What the service does

Three to six sentences in plain words. What the users see, which components there are, and what may go wrong around them (the network, crashes, timeouts) that the implementation must survive.

## Files and owners

| File | What it is | Who may change it |
|---|---|---|
| `<Module>.tla` | the spec: every behavior the service may have | the owner of the service |
| `<Module>Props.tla` | the properties, stated over the spec's variables | the owner of the service |
| `<Module>Trace.tla` and its cfgs | the acceptance test: how a log is checked against the spec | the owner of the service |
| every `.cfg`, `MC*.tla` and `hand-mutants/` | the models the checks run on, and the evidence each property can fail | the owner of the service |
| `CONTRACT.md` | this file | the owner of the service |
| `<implementation paths>` | an implementation | the implementer |

An implementer's change touches the last row only. A change that also touches a row above it is a change to the contract, and it needs the owner's review on its own. The owner tags the commit that is handed over (for example `handoff`), and the first acceptance step checks these files against it.

## Interface

One row per operation the implementation exposes or performs, including the ones the environment triggers (a timer firing, a restart).

| Operation | Allowed when (the guard in `<Module>.tla`) | Effect |
|---|---|---|
| | | |

Where a comment in the spec and a formula disagree, the formula is the contract. Say so in this section.

## Properties

One line per property in `<Module>Props.tla`: its name and the owner's sentence. Point to `PROPERTIES.md` for the formulas.

## Assumptions about the environment

What the implementation may rely on and what it may not: which messages can be lost, repeated or reordered; which components can crash and what survives a crash; what the fairness in the spec stands for in the real system (a retry loop, a scheduler, a lease timer). An implementation that relies on something not listed here is wrong, even if every check passes.

## Logging plan

One row per spec action the code can observe. The order of records in the log has to be an order the spec allows, so say exactly when each one is written:

- a record of a committed effect (a booking, a state change) is written after the commit, and before anything that lets another component act on it, such as handing a reply to the network;
- a record of a message leaving is written immediately before it is handed to the network, so that its receiver's record can never come first;
- a record that ends something (a confirmation, a completion) is written before the work that would repeat it stops, and nothing that the spec forbids afterwards is logged after it.

| Spec action | Code location | Record | Written when |
|---|---|---|---|
| | | `{"op":"...", ...}` | |

Add a row for each event the code cannot observe (a lost message) and say how the TraceSpec treats it.

## Acceptance

The exact commands that decide whether a build is accepted, in order. For example:

1. The owner's precondition, before the handoff: `./tla check` on every cfg meets its `@expect`, with every witness reached and full coverage. It shows the checks pass on the spec; it says nothing about the build.
2. The owner's files are unchanged: `git diff --exit-code handoff -- <every owner file and folder above>` prints nothing, on the implementer's branch as committed.
3. The owner runs the build, with the owner's own fault injection, and keeps every log from those runs, including the named fault runs. The implementer does not choose which logs count, and a log the implementer hands over is a claim, not evidence.
4. Every one of those logs is checked with `./tla validate --log <file> --spec my-system/<Module>Trace.cfg` and reports "trace accepted".
5. The runs include the faults listed above, and at least one fault that `DECISIONS.md` lists as left out of the model: name them.

Say what an acceptance does not cover: runs that were not logged, faults that were not injected, variables that are not logged, and whether the logger records what the code did when it did it.

## Out of scope

Out of scope means not modelled and not verified. It never relaxes a property or an assumption above. If the implementation must survive it anyway, say so under Assumptions.

List what the model leaves out. A change to this list is a change to the contract.
