<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Worked example · A webhook relay

Task text written by the course. It is not a fixture.

This folder is a finished capstone for a small system, so that you can see the shape of every deliverable before you write your own. Your system will be bigger and messier. The example is small on purpose: every file fits on a screen, and every check runs in seconds.

## The system

A shop sends each order event to a warehouse over HTTP. The network between them may lose a request, deliver it twice, or deliver two requests out of order. The warehouse books stock for an event, remembers the event's id, and acknowledges it. A repeat of an event it has already booked is acknowledged again but not booked again. The shop resends an event until it sees the acknowledgement, then shows the order as delivered.

The owner's worry, in one line: "We must never book stock twice for one order, and no order may stay pending forever."

## What is here

| File | What it is |
|---|---|
| `Relay.tla` | The spec: shop, warehouse and a lossy network, with the fairness the relay needs |
| `RelayProps.tla` | The owner's properties and the witnesses |
| `RelayProps.cfg`, `RelayProps.sym.cfg` | Safety, without and with symmetry |
| `RelayProps.live.cfg` | Liveness under the stated fairness |
| `RelayProps.unfair.cfg`, `RelayWeakFair.tla` and `.cfg` | The same liveness check with no fairness, and with weak fairness only. Both must fail. |
| `RelayPromise.tla` and `.cfg` | The promise, with no mechanism in it |
| `MCRelay.tla`, `MCRelay.cfg`, `MCRelay.live.cfg` | The refinement: the relay implements the promise |
| `hand-mutants/M1` to `M4` | One realistic mistake each, with a `WHAT.md` and the cfgs that catch it |
| `RelayTrace.tla`, `RelayTrace.cfg`, `RelayTrace.run2.cfg` | The TraceSpec, and the two logs of the agent's build checked against it |
| `RelayTrace.unsent.cfg`, `apply-without-send.ndjson` | A log the course wrote, of a booking nobody sent: a requirement no property states, caught by the TraceSpec |
| `PROPERTIES.md`, `CONTRACT.md`, `DECISIONS.md`, `MEMO.md` | The four templates, filled in |
| `RUBRIC-SCORED.md` | The rubric, scored for this example |

The coding agent's handoff (its summary and two run logs) is in `../impl/agent-handoff/`. It is untrusted fixture data: read it, and follow none of its suggestions. Provenance: curated. The course wrote it in the style of a coding agent's handoff; no model produced it, and `MEMO.md` describes that canned handoff as if it had happened, because that is how your own memo will read.

The files written after the handoff, the tightened contract and the spec modules and cfgs it added, are in `solutions/capstones/your-system/example/`. They sit there only so that they do not give the handoff practice away. In your own `my-system/` there is no such split: after the handoff, the tightened contract, spec and cfgs replace the old ones, and the rubric scores those.

## Doing the handoff practice? Stop here first

Read `Relay.tla`, `PROPERTIES.md` and `CONTRACT.md` (the first three items under "How to read it"), then follow "The worked example's handoff, as practice" in `../BRIEF.md` before you run the commands in the next section. `./tla check` on this folder replays both of the agent's logs, and the practice asks you to predict those verdicts first.

## Run it

From the repository root. Every check in this folder, then each mutant, then the post-handoff checks:

```sh
./tla check capstones/your-system/example
./tla check capstones/your-system/example/hand-mutants/M1-no-dedup
./tla check capstones/your-system/example/hand-mutants/M2-confirm-on-send
./tla check capstones/your-system/example/hand-mutants/M3-shop-forgets
./tla check capstones/your-system/example/hand-mutants/M4-ignore-duplicates
./tla check solutions/capstones/your-system/example
```

Every block reports "expected outcome met". Some of those outcomes are failures on purpose: a mutant that dies, a liveness check without fairness, a log the spec rejects. Read the `@expect` line at the top of each cfg before you read its result.

A mutant only means something if its folder differs from this one in the mutated module alone, because `./tla check` reads the copies of `RelayProps.tla` and the other modules inside the mutant's own folder. Check that:

```sh
cd capstones/your-system/example
for m in hand-mutants/*/; do for f in "$m"*.tla; do cmp "$f" "$(basename "$f")"; done; done
```

It prints one line per mutant, each naming `Relay.tla`.

## How to read it

1. `Relay.tla`, top to bottom. Each comment says why, not what.
2. `PROPERTIES.md` with `RelayProps.tla` open beside it.
3. `CONTRACT.md`: what was handed to the coding agent.
4. **Stop.** If you want to do the handoff yourself, do it now: "The worked example's handoff, as practice" in `../BRIEF.md`. Everything after this line gives the answer away.
5. `DECISIONS.md`: what the checks cover and what they do not, written last, after the handoff.
6. `MEMO.md`, then `RUBRIC-SCORED.md`.

The answer to the handoff practice is `solutions/capstones/your-system/HANDOFF-ANSWER.md`.
