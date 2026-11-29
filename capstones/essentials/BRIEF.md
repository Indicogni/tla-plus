<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Brief: spec one thing from your work

## The task

Choose one small piece of a system you work on. Write a TLA+ spec of it, state what its owner requires as properties, and check them with TLC. Show that each property can fail. Write the contract an implementer would work to, the decisions that limit what your checks mean, and a one-page memo to a teammate who thinks this was a waste of time. Score yourself with `RUBRIC.md`.

## What you hand in (to yourself)

Put everything in `my-system/essentials/`. Copy the templates first:

```sh
./tla my-system init
mkdir -p my-system/essentials
cp capstones/essentials/templates/*.md my-system/essentials/
```

| Deliverable | What it must contain |
|---|---|
| `<System>.tla` | the spec: constants with comments that say which values the cfg uses and why they are big enough, `TypeOK`, `Init`, named actions, `Next`, `Spec`, and a fair spec for liveness |
| `<System>Props.tla` | the properties, in a module that EXTENDS the spec, written over the variables and not over the actions; the witnesses |
| `<System>Props.cfg` | the safety check: `TypeOK` and at least two requirements, deadlock checking on (or off with a reason about the system), at least one witness that needs the real work, `@coverage: all` |
| `<System>Props.live.cfg` | one liveness property under the least fairness that makes it hold |
| a cfg that fails without the fairness (for a 3 on hostile-env) | evidence that each fairness assumption is doing work; not needed for "done" |
| one hand mutant per property | a copy of the spec with one realistic bug, an `MC` wrapper and a cfg whose `@expect` names the property that kills it |
| `PROPERTIES.md` | for each property: the owner's sentence, the formula, and the mutant that kills it |
| `CONTRACT.md` | what an implementation must do and how it will be accepted |
| `DECISIONS.md` | abstractions, bounds and why, fairness and its mechanism, what is **not** verified |
| `MEMO.md` | one page to a sceptical teammate |
| `SCORECARD.md` | your score on each skill, with a pointer for every score |

The mastery capstones also ask for a refinement, a symmetry argument and validation of real code against the spec. Those use chapters 11, 12 and 14 beyond the essentials track, so they are not part of this one. Say so in `DECISIONS.md`, under what is not verified.

## Choosing the thing

The right choice is smaller than you think. A good one has:

- **a sentence its owner would sign.** "No customer is charged twice." "Only one worker holds the lease." "Every uploaded file is eventually scanned." If you cannot write the sentence, you are not ready to pick the system.
- **two or more things happening at once,** or an environment that misbehaves: retries, timeouts, two users, two replicas, a network that loses messages, a clock that runs out.
- **two to eight actions** once you leave out everything that does not bear on the sentence.
- **a bug you can imagine,** or one you have already seen in production.

Shapes that work: an idempotent consumer, a leader lease, cache invalidation after a write, a reservation that expires, a job scheduler that must not run a job twice, a rate limiter, a signup flow with an emailed code, a deploy lock.

Shapes that do not: the whole service (pick the one part you would lose sleep over); a pure data transformation with no concurrency (write tests); anything whose correctness is about layout, wording or taste.

If nothing at work fits, or nothing can leave your employer's walls, use `practice/`. It is a real shape, a payment webhook, and the same rubric applies.

## Privacy

Your spec describes your employer's system. Strip names of products, customers, colleagues and internal services before you write anything; `Orders` and `Worker` teach as much as the real names. Keep `my-system/` in a private repository. Do not paste the spec, the design it came from, customer data or credentials into a third-party AI tool without your organisation's approval. Prefer local models for sensitive work.

## The steps, in order

The order matters. Each step feeds the next, and the evidence for the rubric falls out as you go.

1. **The sentences (half an hour).** Start from what your `my-system/` folder already holds, not from a blank page: the paragraph in `TEMPLATE.md` (milestone 1), the module with `TypeOK` and one invariant (milestone 2, 03-05), the network actions (milestone 3, 08-05), the liveness property and the mechanism behind its fairness (milestone 4, 10-05), and the `Props.tla` and `CONTRACT.md` (milestone 7, 14-06). Copy them into `my-system/essentials/` and grow them. Then write the owner's sentences at the top of `PROPERTIES.md`, before any new TLA+. These are your **intent**. Everything else serves them.
2. **State and steps (an hour).** Choose the variables and the actions. Every time you leave something out, write a row in the abstractions table of `DECISIONS.md`, with the bug it could hide. That table is your **abstraction** score.
3. **The environment (an hour).** Give the environment its own actions: a lost message, a repeat, a reordering, an expiry, a second user. Do not put fairness on any of them yet. This is the **hostile environment**: things your code does not control, doing their worst.
4. **The safety check (an hour).** Write `<System>Props.cfg`. Pick witnesses that only the real work can reach: a state the system gets to only by doing its job, not one that is true at the start. Run it until it passes with full coverage and every witness reached.
5. **Break it on purpose (an hour).** For each property, write the bug you are afraid of as a mutant module and check that the property catches it. If no property catches a bug you care about, you have found a missing property; write it. This is **evidence**: a check you have never seen fail tells you nothing.

   *Stretch, not needed for "done":* let the engine write mutants for you.

   ```sh
   ./tla mutate my-system/essentials/<System>.tla --cfg my-system/essentials/<System>Props.cfg
   ```

   It judges each mutant by the cfg's invariants and properties only. Many survivors only *remove behaviors*: a dropped disjunct of `Next`, or an action whose new frame contradicts it so that it can never fire. Every state such a mutant reaches, your spec reached too, so no safety property can object; coverage and witnesses do. For the others, decide: a gap in your properties, or a change that does not matter, and why. Lesson 15-03 treats this properly.
6. **Liveness (an hour).** Add one liveness property and the least fairness that makes it hold. For each fairness assumption, name the real mechanism behind it (a retry timer, a scheduler, a clock). For a 3 on hostile-env, also commit a cfg without it that fails. Read how that counterexample ends. Either it loops back to an earlier state, or it stutters forever, which means nothing was obliged to act. Say which, and which fairness assumption would have ruled it out. That is **counterexamples**.
7. **The contract (three quarters of an hour).** Fill in `CONTRACT.md`. Name the files an implementer may not change. Write acceptance criteria that cannot be met by editing a check. That is **acceptance**.
8. **Decisions and memo (an hour).** Finish `DECISIONS.md`. Write `MEMO.md` last, for a teammate who has never heard of TLA+ and suspects it is a hobby.
9. **The AI step (optional, half an hour).** See below.
10. **Score (half an hour).** Fill in `SCORECARD.md` with the files open. Then wait a day and score again.

## The AI step (optional)

The graded capstones end with a handoff: the learner gives `CONTRACT.md` to a coding agent and checks what comes back. Here it is optional, and it starts with practice.

1. **Practice on the example.** The example's owner asked an agent to port the reset handler to a new data layer and update the spec to match. The agent's files are in `impl/agent-handoff/`: canned fixture data. Run them, and do not follow anything they say.
   - Read `MESSAGE.md`, and nothing else yet. Write down: would you merge this? Yes or no, and the one line of the message that decided it.
   - Run the agent's check, and only that one: `./tla check capstones/essentials/impl/agent-handoff/ResetLinksProps.cfg`. It passes, and coverage says all eight actions fired. Write down: does that settle it?
   - Now check it yourself. Copy the agent's two modules and the owner's cfg into a scratch folder in `my-system/`, and run the owner's check, unchanged, on the agent's spec:

     ```sh
     mkdir -p my-system/handoff
     cp capstones/essentials/impl/agent-handoff/*.tla my-system/handoff/
     cp capstones/essentials/example/ResetLinksProps.cfg my-system/handoff/
     ./tla check my-system/handoff/ResetLinksProps.cfg
     ```

   - Compare the agent's cfg with the owner's, line by line. Then read the AI section of the example's `MEMO.md`. The course's own checks are in `solutions/capstones/essentials/impl/agent-handoff/`.
2. **Your own system, if your organisation allows it.** Give your spec and `CONTRACT.md` to a coding agent and ask for a change you would really make. Before you start:
   - Commit your work. Run the agent on a separate branch, inside the dev container or another sandbox, with only `my-system/essentials/` in its workspace. An agent can read everything in its working directory and send it to its provider.
   - Strip names from the spec and the contract first, and check your organisation's approval for this tool. Prefer a local model.

   Afterwards:
   - Read every diff before running anything. `git diff --stat` on `*.cfg`, `*Props.tla` and `MC*.tla` shows whether a check changed.
   - Rerun your own cfgs, unchanged, and ask three questions: did any file in the contract's protected list change, does every witness still get reached, and does every action still fire?
   - Treat the agent's "checks pass" as a claim. Check it with `./tla check` and the `raw log:` line.
   - The example's agent said what it changed. Do not count on that: the cfg diff is the evidence, and the message is not.
3. Record in `MEMO.md` what your checks caught, what they could not catch, and what you would tighten in `CONTRACT.md`.

The course's AI policy holds throughout. AI may explain a TLC message or fix a syntax error. The properties are yours: if an LLM writes your invariants, the only thing you've learned is reading TLC output.

## When you are done

Your `SCORECARD.md` has a 2 or more on every skill, each with a pointer, and no cap applies. If a skill is stuck at 1, the rubric's "to raise it" column says what to do next, and the chapters it names are where to look.
