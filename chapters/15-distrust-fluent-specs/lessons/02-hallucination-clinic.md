---
id: 15-02
title: Hallucination clinic
minutes: 45
track: essentials
lab: plausible-lie
lab_model: 15-distrust-fluent-specs/ai/3-lease-lock/output/LeaseLock
recall: [03-03-b, 00-04-a, 15-01-a]
skills: [evidence, counterexamples]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 03-03 (how `./tla` checks a witness), one from 00-04 (the one question to ask of any evidence), and one from 15-01 (two configuration-side ways a passing spec can still be wrong). Today you use all three on six specs, in one sitting.

## COMMIT

The clinic has six AI-written specs, each with a confident message: a rate limiter, a lease lock, a message log, a seat counter, a semaphore and a drawbridge. They are 15-ai2 to 15-ai7. Two of them are correct. The rule of the clinic: run the tools before you read a spec closely, and let the output tell you where to look.

Two predictions first. The lease lock's message argues for mutual exclusion from the guard on `Acquire`:

```tla src=chapters/15-distrust-fluent-specs/ai/3-lease-lock/output/LeaseLock.tla
\* A client whose lease has run out takes a fresh lease.
Acquire(c) ==
    /\ ~Live(c)
    /\ lease' = [lease EXCEPT ![c] = clock + LeaseTime]
    /\ UNCHANGED clock
```

```commit
id: a
kind: choice
prompt: The lease lock's cfg has two clients and checks MutualExclusion: at most one client holds a live lease. What does TLC report?
choice: x | No violation: a client can only acquire when its lease has run out. | misc=lease-is-exclusive
choice: y | An error: Live(c) is undefined in the initial state. | misc=confuses-error-violation
choice: z | A violation, with a short trace. | correct
feedback: x | Read the guard again: whose lease does it look at? "My lease has run out" and "nobody holds a live lease" are different conditions, and the message slid from one to the other.
feedback: y | Every lease starts at 0 and the clock at 0, so Live(c) is FALSE for every client in the initial state: well defined, and the reason both clients may acquire.
```

The rate limiter's message says the model "should come back clean". Its `Refill` saturates the bucket with `Min(tokens + 1, Capacity)`, and the module says `EXTENDS Naturals`.

```commit
id: b
kind: choice
prompt: You run ./tla check 15-ai2 on the rate limiter. What stops it first?
choice: x | SANY, on an unknown operator, before TLC starts. | correct
choice: y | TLC, with a violation of RateRespected. | misc=undefined-name-at-runtime
choice: z | TLC, with an error when it first evaluates Refill. | misc=undefined-name-at-runtime
feedback: y | TLC never gets that far. Before any state is computed, SANY resolves every name in the module against its definitions and the modules it extends.
feedback: z | That is how a name that exists fails on the wrong kind of value, such as Len applied to a set; you meet it in the Warm-up. A name that is defined nowhere is caught earlier, by SANY, whether or not the action would ever be taken.
```

## LAB

Run the whole clinic. Each command checks one item with its author's cfg; 15-ai4 also runs a course cfg beside it.

```sh
./tla check 15-ai2
./tla check 15-ai3
./tla check 15-ai4
./tla check 15-ai5
./tla check 15-ai6
./tla check 15-ai7
```

The output says which items the course built as flawed. The LAB is these six runs and one line for each, written before you open the spec: the line of output that tells you where to look ("SANY stops on …", "coverage gap on …", "a pass: run `ai-check` next"). That fits in the lesson's time. Each item's `README.md` then takes the item further, with a fix or the evidence for a correct one; those are AI items, off the core clock, and you can do them over several sittings.

The first two, as you will see them:

:::expected 15-distrust-fluent-specs/ai/2-rate-limiter/output/RateLimiter

:::expected 15-distrust-fluent-specs/ai/3-lease-lock/output/LeaseLock

:::reveal a
A violation of `MutualExclusion`, in a trace of {{fact 15-distrust-fluent-specs/ai/3-lease-lock/output/LeaseLock trace_states}} states ({{fact 15-distrust-fluent-specs/ai/3-lease-lock/output/LeaseLock trace_steps}} steps): one client acquires, then the other acquires while the first lease is still live. The guard asks whether the caller's own lease has run out. It never asks about anyone else's. The tag is `missing-enabling-condition`, and the message's argument is true of each client separately and false of the pair.
:::

:::lab plausible-lie model=15-distrust-fluent-specs/ai/3-lease-lock/output/LeaseLock caption="What you're looking at: the lease lock's states as TLC explored them, and its trace. Find the step where the second client acquires, then the guard in Acquire that allowed it."
:::

:::reveal b
SANY, with "Unknown operator: `Min'." and the line and column. The standard module `Naturals` defines `+`, `-`, `*`, `..`, `<` and friends; it has no `Min`. Many programming languages do, which is why the name looks so natural in a spec. The tag is `hallucinated-operator`. The cheapest repair is one line that defines `Min`, and then the real check can begin.
:::

## REASON

If you trusted the lease lock's argument, notice how it was built: a true sentence about the guard, then a conclusion that needs a different guard. That is what a plausible lie looks like in a spec. No single sentence is false. The step between two of them is.

If you expected TLC to fail when it first evaluated `Min`, you were thinking of a different mistake: a name that exists, applied to the wrong kind of value, which only TLC can see. The Warm-up has one. A name that exists nowhere is SANY's to catch, before any state is computed and whether or not the action would ever run.

You will not catch that by reading faster. You catch it by changing the order you do things in. Reading first means you check the spec against the author's story, and the story is the part written to convince you. Running first means the story has to agree with the output.

:::fold Write something before opening: why run the tools before reading closely? Reading is how you review a pull request.
Because once you have read the story, you see the spec through it. A tool has no story: SANY does not know what `Min` was meant to do, TLC does not know what the guard was meant to check. Run them first, and you read the spec with a question in hand ("why can two clients acquire?") instead of a conclusion ("the guard makes it exclusive").
:::

Here is the order the clinic uses. Each step is cheap, and each catches failures the previous one cannot.

1. **SANY.** Does it parse, and is every name defined? That catches `hallucinated-operator` and a misspelt name before any state is computed.
2. **The author's cfg.** What does TLC say? An error or a violation ends the question of whether there is a flaw.
3. **Coverage and witnesses.** Did every action fire, and is every witness reached? A pass with a gap here says the model never went where the claim is about: an `over-constrained-init`, a `CONSTRAINT`, a model too small.
4. **Mutation.** Do the properties notice when the spec is broken on purpose? A property that kills nothing is about nothing (`vacuous-property`), or about types only.
5. **Read.** The cfg first: the constants, and which properties it names. Then the spec, against the requirement, with the questions the first four steps gave you.

`./tla ai-check <file.tla>` runs the first four steps in one go on anything an assistant hands you. It makes no network calls. Name a cfg with `--cfg` when the module has several.

The order also tells you when to stop. If SANY fails, there is nothing to measure yet: fix the name and run again. If the author's cfg reports a violation, you have your flaw, and the trace tells you where to read. Only a pass sends you further down the list, and every plausible spec's first run is a pass, by definition. That is the uncomfortable part of the clinic: the specs that need the most care are the ones whose first run is green.

:::tlc src=chapters/15-distrust-fluent-specs/ai/6-semaphore/output/Semaphore.cfg
`./tla ai-check` runs SANY, then TLC with the cfg next to the module, then coverage and every `@witness` in the cfg header, then the systematic mutants of `./tla mutate`, judged by the cfg's invariants and properties. It runs at most twelve mutants, so the report is a sample of the list. Each mutant is either killed (some property fails on it), survives, or is discarded because it does not parse, TLC reports an error, or it runs too long. Mutants run with deadlock checking off, so a dropped action shows up as a survivor, never as a deadlock; check it separately, with coverage, a witness or a deadlock run.
:::

Two of the six are correct, and that matters as much as the four that are not. If every AI item were wrong, you would learn to reject AI output on sight, which is as uncalibrated as accepting it. For a correct item, "I found nothing" is not the answer. The answer is evidence a sceptic would accept:

- coverage is full, so every action did something;
- each witness needs the real work, so the model went where the requirement is about;
- the properties kill the mutants that break the requirement, and you can say why each survivor does not.

:::fold Write something before opening: a correct item's mutation report has survivors. Does a survivor mean the properties are too weak?
Not by itself. A survivor is either a real gap or a change the requirement does not care about. Dropping a whole action from `Next` removes behaviors, and fewer behaviors can only make an invariant easier to satisfy: no invariant can kill that mutant, but deadlock checking, coverage or a witness can. A survivor you can explain is evidence. A survivor you cannot explain is homework.
:::

The clinic also practises a habit you will need with real assistants: their messages mix true results, guesses and conclusions in one confident voice. Read each sentence and ask which kind it is. "TLC reported no violation" is checkable in your terminal. "Should come back clean" is a guess. "So compaction is safe" is a conclusion, and it is only as good as the property it rests on.

:::did-not-show
Each clinic run checks one item against its author's cfg, with the constants that cfg chose. A pass shows no violation in that model and nothing about bigger ones. Mutation measures the properties against small textual changes, not against every possible bug. None of these runs connects a spec to code.
:::

:::doesnt-buy
The clinic finds flaws the tools can see. A spec can parse, pass, reach every witness, kill every mutant and still model the wrong system, because the author misunderstood the requirement and wrote properties that agree with the misunderstanding. Only reading the requirement against the properties catches that.
:::

## IN YOUR EDITOR

Two items of the safe-AI checklist from 00-04 matter most in this chapter. Skim every spec, cfg and diff an assistant hands you for unsafe content (network calls, shell commands, edits to protected files) before you run it, and run it inside the dev container; the close review for correctness still comes after the tools. And keep proprietary specs, customer data and credentials out of third-party AI tools unless your organisation has approved it; strip identifiers before you paste a spec anywhere.

The six items are `chapters/15-distrust-fluent-specs/ai/2-rate-limiter/` to `ai/7-drawbridge/`. Run the full report on any one of them, for example:

```sh
./tla ai-check chapters/15-distrust-fluent-specs/ai/6-semaphore/output/Semaphore.tla
```

Check this lesson's exercises with:

```sh
./tla check 15-02
```

The lease lock, as delivered:

{{output 15-distrust-fluent-specs/ai/3-lease-lock/output/LeaseLock}}

## PRACTICE

**Warm-up.** An assistant's waiting room borrows an operator from the wrong data structure. SANY is happy; TLC is not.

**Core.** An assistant's vault door, claimed correct. It is. Write the property and the cfg, then show the evidence: full coverage, a witness, and a broken vault your property catches.

**AI items.** 15-ai2 to 15-ai7: the clinic. For each, a verdict and the evidence behind it.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 15-02, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "15-02 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 15-02-a
q: In what order does the clinic check an AI-written spec, and why that order?
a: SANY, the author's cfg, coverage and witnesses, mutation, and only then close reading. Each step is cheap and catches what the previous cannot, and reading last means you read with a question instead of the author's story.
```

```card
id: 15-02-b
q: An AI item may be correct. What evidence shows it?
a: Full coverage, witnesses that need the real work, and properties that kill the mutants which break the requirement, with every survivor explained.
```
