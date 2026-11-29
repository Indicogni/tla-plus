<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Properties: <system>

Write the owner's sentences first, before any TLA+. Fill in the rest as the spec grows. Every row needs all of its columns: a property with no mutant has never been seen to fail, so it tells you nothing yet.

## The owner's sentences

1. 
2. 
3. 

## Properties

| Property | Sentence | Formula (as in `<System>Props.tla`) | Kind | Killed by | What the trace shows |
|---|---|---|---|---|---|
| | | | invariant / action property / liveness | `MC<Mutant>.cfg`: `@expect: …` | one sentence, true of every shortest trace |

"Kind" decides where the property goes in the cfg: an invariant under `INVARIANT`; an action property (`[][P]_vars`) or a liveness property under `PROPERTY`, liveness in the `.live.cfg`.

## Witnesses

A witness names a state only the real work can reach, never one true at the start. A state cannot remember its past: if what you need is something that happened (a race, a duplicate), name a state that only that history can produce, or add a history variable that no action reads (the example's `PROPERTIES.md`, "Why a history variable").

| Witness | The state it names | Why only the real work can reach it |
|---|---|---|
| | | |

## The set as a team

For at least one property, show that the others miss its mutant: committed cfgs in which that mutant passes every other property, safety and liveness, with witnesses and full coverage. Liveness goes in its own `.live.cfg`.

| Mutant | Passes (cfg) | Caught only by |
|---|---|---|
| | | |

## What `./tla mutate` left alive (stretch)

Optional for the essentials track; lesson 15-03 goes further. Run `./tla mutate my-system/essentials/<System>.tla --cfg my-system/essentials/<System>Props.cfg`. It judges mutants by the cfg's invariants and properties only. For each survivor, decide: a gap in your properties (then write the property), a change that only removes behaviors (every state it reaches, your spec reached too, so safety cannot object; coverage and witnesses can), or a change that does not matter (say why).

| Survivor | Action | Verdict and reason |
|---|---|---|
| | | |
