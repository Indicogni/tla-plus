---
id: 14-06
title: Three implementations, one contract
minutes: 45
track: essentials
lab: none
recall: [14-05-a, 14-03-b, 11-05-b]
skills: [acceptance, evidence]
milestone: 7
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 14-05 on the three files of a contract, one from 14-03 on the three suspects when a replay diverges, and one from chapter 11 on an AI summary that claimed more than its check covered. That last kind of claim is the subject of this chapter's AI item, and of the workflow this lesson ends with.

## COMMIT

Imagine handing the contract from 14-05 to an agent and getting back three implementations of the lease server: `impl/lease_a.py`, `lease_b.py` and `lease_c.py`. All three are short, tidy and plausible, and their docstrings say they follow `CONTRACT.md`. They carry provenance `curated`: the course wrote them in the style of agent output, to show two failure classes beside a correct version, and makes no claim about how often any model produces them.

`diff` makes the three short to compare. Each differs from A in one line of code, and in what its docstring claims:

| | The change from A | What it implements |
|---|---|---|
| A | none | the formulas in `LeaseKV.tla` |
| B | `renew` checks `holder == client`, not that the lease is valid | its own idea: "renewal keeps the lease with its holder" |
| C | `write` checks `holder == client`, not that the lease is valid | the comment above `Write` in `LeaseKV.tla`: "The holder writes the register." |

The contract's acceptance test is the owner's TraceSpec, `specs/LeaseKVTrace.tla`, which matches every record with `LeaseKV`'s own actions and guards and checks `LeaseKVProps` during the replay. `sim.py` drives each implementation with seed 8: two clients acquiring, writing, renewing and releasing, with some requests delayed or duplicated. In the seed 8 run, a delayed renewal reaches the server after the lease it renews has run out, while its client is still the holder. No client asks to write after its lease has run out.

```commit
id: a
kind: choice
prompt: Each implementation's seed 8 log is replayed through the owner's TraceSpec. Which logs are accepted?
choice: x | All three: the agent wrote each one from the same contract. | misc=accepted-means-correct
choice: y | A and C. | correct
choice: z | Only A. | misc=log-sees-everything
choice: v | A and B. | misc=ignores-guard
feedback: x | Writing from the contract is not the same as meeting it. B grants the late renewal, and the owner's MatchRenew needs Renew's guard, which is false by then.
feedback: z | C's change matters only for a write after the lease ran out, and seed 8 has none. A log can only show a bug that the run actually hit.
feedback: v | B's late renewal makes the right change to expires; what is wrong is that it was allowed at all. The owner's MatchRenew is LeaseKV's Renew, guard included, so no step matches it.
```

In the same scenario, the agent also hands you a TraceSpec for the service, `exercises/06-ex2-same-source/AgentLeaseTrace.tla` (curated too). Its matchers restate the rules as the agent understood them. Its cfg checks `TypeOK` and acceptance, and none of the owner's properties.

```commit
id: b
kind: choice
prompt: The agent's own TraceSpec replays B's seed 8 log. What does it report?
choice: x | Rejected at the same record as the owner's TraceSpec: a log is a log. | misc=same-source-agreement
choice: y | Trace accepted. | correct
choice: z | Rejected at the late renewal: the agent's matchers check the record's tick against the spec's clock. | misc=shadow-sees-everything
feedback: x | The verdict depends on the log and on the matchers that read it. The agent's renew matcher encodes the agent's reading of "renew", and B was written from the same reading.
feedback: z | They do, and the ticks agree: the record says 4 and the spec's clock is at 4. Matching the clock says when the request came, not whether the lease was still valid then, and the agent's MatchRenew never asks the second question.
```

## LAB

The owner's TraceSpec on seed 8 for A, B and C, then C on seed 4:

```sh
./tla check chapters/14-specs-meet-code/specs/LeaseKVTrace.cfg
./tla check chapters/14-specs-meet-code/specs/LeaseKVTrace.b8.cfg
./tla check chapters/14-specs-meet-code/specs/LeaseKVTrace.c8.cfg
./tla check chapters/14-specs-meet-code/specs/LeaseKVTrace.c4.cfg
```

The agent's TraceSpec on B's seed 8 log is the starter of exercise 14-06-ex2:

```sh
./tla check 14-06-ex2
```

:::expected 14-specs-meet-code/specs/LeaseKVTrace.b8

:::reveal a
A and C are accepted on seed 8. B is rejected: the first divergence is record {{fact 14-specs-meet-code/specs/LeaseKVTrace.b8 depth}}, a renewal at tick 4 of a lease that ran out at tick 3. C, accepted on seed 8, is rejected on seed 4 at record {{fact 14-specs-meet-code/specs/LeaseKVTrace.c4 depth}}: a write at tick 6 by a client whose lease ran out at tick 6.
:::

:::reveal b
Accepted: the agent's TraceSpec matched all {{fact 14-specs-meet-code/exercises/06-ex2-same-source/AgentLeaseTrace trace_steps}} records of the log the owner's TraceSpec rejects. Add the owner's three properties to the agent's TraceSpec (the exercise) and the same replay stops with `NoRenewAfterExpiry` violated, at the same renewal.
:::

## REASON

If you picked "all three", you took "written from the contract" as "meets the contract". If you picked "A and B", you checked that the renewal did the right thing and forgot to ask whether it was allowed. Now read the code, with the verdicts in hand.

C is the interesting one. It did what the spec's comment says. The formula says `Valid(c)`, which also needs `now < expires`, and `CONTRACT.md` says that when a comment and a formula disagree, the formula is the contract. C implemented the comment instead of the formula. It passed seed 8 because, in that run, no client wrote after its lease had run out. Seed 4 has one.

Seed 8 catches B and misses C. Seed 4 catches C and misses B: `specs/LeaseKVTrace.b4.cfg` accepts B's seed 4 log. Run one seed, and you ship one of the two bugs.

:::fold Write something before opening: B's seed 8 log is accepted by the agent's TraceSpec and rejected by the owner's. Who wrote each, and from what?
The owner wrote `LeaseKVTrace` from `LeaseKV.tla`: its `MatchRenew` is `LK!Renew(Entry.c)`, guard included. In the scenario, the agent wrote `AgentLeaseTrace` and B from one reading of the contract, in which a renewal needs only the holder. The two artefacts agree because they share a source, not because either is right.
:::

That is **same-source failure**: an implementation and the check that accepts it, both derived from the same understanding, so that a misunderstanding passes straight through. It is not special to agents. A developer who writes the code and its tests in one sitting does it too. Agents make it cheap, fast and confident. The defence is not to distrust the agent harder. It is to make sure the check comes from somewhere else:

- the spec and the properties come from the owner (14-05);
- the TraceSpec that runs in CI is the owner's, and matches records with the spec's own actions, never restated rules;
- the owner's properties run during every replay, as a net under the matchers;
- an implementation's pull request does not touch any of the above.

:::fold Write something before opening: the agent's TraceSpec has a single matcher for every refusal, which checks only that nothing changed. What can it never catch?
A refusal the spec would have granted. An implementation that refuses every acquire, renew and write would be accepted: each record says `"ok": false`, nothing changes, and the matcher is satisfied. None of `LeaseKVProps` catches it either: a refusal leaves the spec's variables unchanged, and every property in that file allows such steps. Catching it needs a step-level rule that the spec could not have granted the request, which is what the owner's `RefuseAcquire`, `RefuseRenew`, `RefuseWrite` and `RefuseRelease` say. Exercise 14-06-ex2 asks you to notice this.
:::

Here is the workflow the chapter has been building, as a team would run it:

1. The owner writes the spec, the properties, the TraceSpec and `CONTRACT.md`, and checks the properties on the spec with witnesses and full coverage.
2. An implementer, a person or an agent, gets the contract and writes code that logs per the logging plan. The implementer may run the acceptance test locally as often as they like.
3. CI runs `./tla validate <impl> --seed k` for a list of seeds, plus every committed fixture, with networking disabled. Any rejection fails the build; the log and the divergence are attached to the run.
4. A pull request that changes the spec, the properties, the TraceSpec or their cfgs goes to the owner, separately. An agent that makes CI pass by editing a check has failed the task, however green the result.
5. When a rejection turns out to be the contract's fault (14-03-ex2), the owner changes the contract, in its own pull request, and says why.

In a repository, the fourth step is a `CODEOWNERS` entry and a branch rule. The CI step can be as plain as a loop, with `impl` set to the implementation under review:

```sh
for seed in 1 2 3 4 5 6 7 8; do ./tla validate "$impl" --seed "$seed" || exit 1; done
```

:::did-not-show
TLC replayed one or two logs per implementation through the owner's TraceSpec, with two clients, `Dur = 3` and `MaxTime = 12`. It checked those runs only. It did not check seeds nobody ran, implementations other than these three, the code between records, or whether the logging plan is followed honestly. An acceptance is a fact about one run of one implementation.
:::

:::doesnt-buy
Running the owner's TraceSpec in CI buys an acceptance test that the implementer cannot quietly weaken, as long as the workflow's fourth step holds: implementers' pull requests never change the contract files. Here it catches both bugs, B on seed 8 and C on seed 4. It does not buy coverage of the seeds you did not run: C passes seed 8. It does not protect you from an owner's TraceSpec that is itself loose. Coverage of the matchers, many seeds, and the properties running underneath are three ways to narrow that gap.
:::

## IN YOUR EDITOR

The implementations are in `chapters/14-specs-meet-code/impl/`; their committed logs are in `impl/fixtures/`. Check this lesson's exercises and specs with:

```sh
./tla check 14-06
```

B's seed 8 log through the owner's TraceSpec:

{{output 14-specs-meet-code/specs/LeaseKVTrace.b8}}

With Python 3.10 or newer, run more seeds yourself: `./tla validate lease_c --seed 5`. Before it runs anything, the engine scans `impl/` for obvious imports of networking, process, thread and file modules, for `os` beyond `os.path`, and for `open`, `eval`, `exec` and run-time name lookups. It is a lint, not a sandbox: code written to get past it can. Read delegated or AI-written code before you run it, and run it inside the dev container (lesson 00-04 says what that does not isolate).

## PRACTICE

**Warm-up.** The owner's TraceSpec, missing `MatchWrite`. Write it from the contract's own action, and check that it rejects C's seed 4 log at the right record.

**Core.** The agent's TraceSpec accepts B. Bring the owner's properties into it, without touching its matchers, and watch the same replay fail. Then explain what its refusal matcher can never catch.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 14-06, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "14-06 check your explanation" in `HINTS.md`.

## YOUR SYSTEM

Milestone 7: a logging plan, a `CONTRACT.md` and a `Props.tla` for your system.

Work in `my-system/` (run `./tla my-system init` if you have not), in a private repository. Strip identifiers from anything you share, and do not paste proprietary designs, customer data or credentials into a third-party AI tool without your organisation's approval.

1. Take the spec from your earlier milestones. List every action, including the environment's: crashes, timeouts, messages lost.
2. Write the logging plan as a table: for each action, the code location that performs it, the record it writes, the fields, and the moment it is written (when the effect becomes visible). Add a row for every internal event your code logs that the spec has no action for, and say how the TraceSpec will treat it. Log only the fields the spec needs. Never log credentials, tokens or personal data; use opaque ids instead. Keep real logs in `my-system/` (private), and never commit them as fixtures or paste them into a third-party tool.
3. Write `<YourModule>Props.tla`: at least one invariant and one action property, stated over variables, never over action names. Break your spec on purpose once per property and see it fail.
4. Write `CONTRACT.md` with the sections of `specs/CONTRACT.md`: what the service does, files and owners, interface, properties, logging plan, acceptance, out of scope. Name the owner of the spec and the properties.
5. Check the properties on the spec with `./tla check`, with a witness and full coverage.

Tick milestone 7 in `my-system/MILESTONES.md` when the properties pass on the spec and each has failed once on a broken copy.

## CARDS

```card
id: 14-06-a
q: What is same-source failure, and what is the defence?
a: An implementation and the check that accepts it, derived from the same understanding, so a misunderstanding passes both. The defence: the check comes from the owner (spec, properties, TraceSpec using the spec's own actions), and implementations never edit it.
```

```card
id: 14-06-b
q: An AI summary says "lease_c passed trace validation on seed 8, so it implements the contract." The TLC output shows seed 8 accepted. Is the summary accurate?
a: No. One seed was accepted. lease_c grants a write after the writer's lease has run out, if a run ever asks for one, and seed 4 does: the replay rejects it. Acceptance covers the run that was logged.
```
