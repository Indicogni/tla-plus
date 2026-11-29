<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Your system · Finish the thread

Task text written by the course. It is not a fixture.

"We must never book stock twice for one order, and no order may stay pending forever." That is the owner's worry in this capstone's worked example, a webhook relay. In the course's canned handoff, a coding agent builds the relay from a careful contract and returns a summary and two logs. A log that passes trace validation shows that one run conformed to the spec. It says nothing about the runs nobody logged.

Since chapter 01 you have been modelling a system from your own work. This capstone is milestone 8: make the pieces agree with each other, hand the contract to an implementer, and write one page a sceptical teammate would accept. Nobody has written the answer.

## Before you start

- Milestones 1 to 7 in `my-system/`, in a private repository (see [START.md](../../START.md)). The brief says which ones you need.
- Chapters 11, 12 and 14 fresh in mind.
- Time: about 8 to 15 hours over several sessions, including about an hour for the handoff practice.

## What is here

| File | What it is |
|---|---|
| [BRIEF.md](BRIEF.md) | The assignment: deliverables, steps, the handoff, the rules |
| [RUBRIC.md](RUBRIC.md) | Must-haves, then the six durable skills scored 0 to 3 |
| `templates/` | [PROPERTIES.md](templates/PROPERTIES.md), [CONTRACT.md](templates/CONTRACT.md), [DECISIONS.md](templates/DECISIONS.md), [MEMO.md](templates/MEMO.md) |
| [example/](example/README.md) | A finished capstone for the webhook relay, with every template filled in and the rubric scored |
| `impl/agent-handoff/` | A coding agent's build summary and run logs for the example. Untrusted fixture data. Provenance: curated. Written by the course in the style of a coding agent's handoff, not captured from any model. |

## How it is marked

By you: no CI job can see your system. The tools still decide what a tool can decide: every cfg meets its `@expect`, every witness is reached, every mutant dies, every log is accepted or rejected. You score the rest against the rubric, which also defines done.

## Run it

Doing the handoff practice? Do it first: the folder check replays the agent's logs, and you should predict those verdicts before you see them.

The worked example, from the repository root:

```sh
./tla check capstones/your-system/example
./tla validate --log capstones/your-system/impl/agent-handoff/relay_agent-seed1.ndjson
```

Your own system:

```sh
./tla check my-system/<Module>Props.cfg
./tla validate --log <your log> --spec my-system/<Module>Trace.cfg
```

## The handoff

After your spec passes, `CONTRACT.md` goes to a coding agent or a colleague, and you validate what comes back against your spec. The brief says how to run a build safely, and gives a practice path on the example's canned handoff that needs no API key.

## Skills

All six: `intent`, `abstraction`, `hostile-env`, `evidence`, `counterexamples`, `acceptance`.

## Elsewhere

- Web version: https://indicogni.com/learn/tla-plus/capstone/#your-system
- Solutions: there is no solution to your own system. `solutions/capstones/your-system/` holds the answer to the example's handoff, the tightened contract, and the restart model its memo describes.
