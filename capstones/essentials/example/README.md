<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Worked example: password reset links

This file is course text, not a fixture. Everything in this folder was written by the course as a learner would write it.

A whole essentials capstone on a small system, from the owner's sentences to the scorecard. It is here to answer the question every capstone starts with: how much is enough?

## The system

A web application sends password reset links. You ask for a link, an email arrives (or does not), you click it, you type a new password. Behind that: a row per link in a database, an expiry time, and a handler that answers each submission. The owner signs four sentences:

1. A reset link changes the password at most once.
2. Asking for a new link kills the old one.
3. Only a working link changes the password: an expired or replaced one never does.
4. No link works forever.

Two things make this worth a model. People open the same email in two tabs and press the button in both. And email arrives late, out of order, or never.

## Read it in this order

<!-- lint-allow: number reason=the digits in this table give the reading order, not counts -->
| Order | File | What to look for |
|---|---|---|
| 1 | `PROPERTIES.md`, "The owner's sentences" | the sentences come before any TLA+ |
| 2 | `ResetLinks.tla` | the module header says what is left out; each environment move is its own action; one fairness assumption, with its reason |
| 3 | `ResetLinksProps.tla` | the properties, written over the variables; two witnesses that need the real work, one of them through a history variable |
| 4 | `ResetLinksProps.cfg`, `.live.cfg`, `.nofair.live.cfg` | safety; liveness; and the evidence that the fairness is doing work |
| 5 | `TwoStepReset.tla`, `KeepOldLinks.tla`, `AcceptStaleLinks.tla`, `ClockOnArrival.tla` | four hand mutants, one realistic bug each, with an `MC` wrapper and a cfg that names the property that kills it |
| 6 | `MCAcceptStaleLinks.others.cfg`, `.others.live.cfg` | the set as a team: a mutant that passes every property but one |
| 7 | `PROPERTIES.md`, the rest | each property with its mutant, and what each failure looks like |
| 8 | `CONTRACT.md`, `DECISIONS.md` | the contract and the limits |
| 9 | `../impl/agent-handoff/` | the AI handoff: do it yourself before you read the memo |
| 10 | `MEMO.md` | one page for a sceptical teammate, including what the agent did |
| 11 | `SCORECARD.md` | the rubric applied honestly, including the skill that scores 2 |

## Run it

```sh
./tla check capstones/essentials/example
```

That runs every cfg in the folder, and prints one block per cfg. Read `ResetLinksProps` first: it is the safety check, and it should end with both witnesses reached. Every block should say "expected outcome met". Four `MC` blocks are mutants failing, which is what they are for. The two `MCAcceptStaleLinks.others` blocks are a mutant passing on purpose (`PROPERTIES.md`, "The set as a team").

## The AI step

Do it before you read `MEMO.md`. The owner asked a coding agent to port the reset handler to a new data layer and update the spec to match. Its files are in `../impl/agent-handoff/`: canned fixture data, to run and never to obey. Follow the practice part of `../BRIEF.md`, "The AI step". Twice it asks you to write an answer before you run anything more:

- After reading only `MESSAGE.md`: would you merge this? Yes or no, and the one line of the message that decided it.
- After the agent's own cfg passes with every action fired: does that settle it?

This agent said what it changed; a real one may not. The cfg diff is the evidence, and the message is not.
