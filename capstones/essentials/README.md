<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Essentials capstone: spec one thing from your work

The essentials track ends here. So far every system was the course's: a kitchen, a thermostat, a lift, a task board. You watched TLC find a lost update, a server that did nothing forever, and a liveness bug that fairness was hiding. This capstone asks for one of yours.

Pick one thing at work that worries you: a retry, a lock, a handoff, a cache, a job that must run once. Specify it. Check it. Break it on purpose and watch the check notice. Write down what the check covers and what it does not. Then score yourself against the six skills the course has been training.

No CI grades this capstone, and nobody sees it unless you show them. That makes honesty the whole game. A capstone you passed by squinting teaches you less than any chapter did.

## Before you start

- The essentials lessons: every lesson of chapters 00 to 03, 06, 09 and 10, plus 04-01, 04-02, 08-01, 08-02, 08-05, 14-05, 14-06, 15-01, 15-02 and 15-05.
- A private place for the work. `./tla my-system init` creates `my-system/`, which git ignores. Keep it in a private repository, never in a public fork, and strip names that identify your employer, customers or colleagues.
- Time: plan for about eight hours, spread over a week. The steps in `BRIEF.md` carry their own estimates.

## What is here

| Path | What it is |
|---|---|
| `BRIEF.md` | the task, the deliverables, and the order to do them in |
| `RUBRIC.md` | the six skills, four levels each, and the caps that stop a vacuous check from scoring as a pass |
| `templates/` | `PROPERTIES.md`, `CONTRACT.md`, `DECISIONS.md`, `MEMO.md` and `SCORECARD.md`, to copy |
| `example/` | a worked example from start to finish: password reset links, specified, checked, mutated, handed to an agent, and scored |
| `impl/agent-handoff/` | what a coding agent returned when the example's owner asked for a change: canned, untrusted fixture data for the AI step in `BRIEF.md`. This agent says what it changed; a real one may not. The cfg diff is the evidence, not the message |
| `practice/` | a system to use if nothing at your work can be modelled: a payment webhook, as a skeleton |

Read the example before you start your own. It is the answer to "how much is enough?"

## Run

```sh
./tla check capstones/essentials/example
./tla check capstones/essentials/impl/agent-handoff/ResetLinksProps.cfg
./tla check capstones/essentials/practice
```

Your own files run the same way: `./tla check my-system/essentials/<System>Props.cfg`.

## Solutions

Your system has no solution; the example is the nearest thing. The practice system's reference spec, properties and mutants are in `solutions/capstones/essentials/practice/`. Open them after you have a passing answer of your own.

Skills: intent, abstraction, hostile-env, evidence, counterexamples, acceptance.

Done when: every row of your `SCORECARD.md` scores 2 or more, each with a pointer to a file or a command, and no cap in `RUBRIC.md` applies.
