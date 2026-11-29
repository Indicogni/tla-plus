<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 15 · Distrust fluent specs

A recap of each lesson in plain words, for when you come back later. It is not a replacement for the lessons: they have the predictions, the runs and the derivations. The messages quoted here are the real ones, from the course's generated output on the pinned tools.

## 15-01 · How plausible specs fail

**The idea.** A plausible spec parses, reads well and passes its author's own check. None of the three is evidence beyond the model that was checked. A pass is a statement about one model: these constants, this cfg, these properties. A spec can be wrong in what it says, and the cfg can stop TLC from seeing it. The two often work together. In the hook, the assistant's `Requeue` holds the wrong variable still, so a requeued job is waiting and running at once, and `MaxAttempts = 1` means no job is ever requeued. The frame bug alone is caught by any model in which a job can retry; the small model alone hides nothing, because there is nothing to hide. Together they pass.

The course names these failures with a fixed **taxonomy** (`ai/TAXONOMY.md`) in three families: what the spec says (`missing-frame`, `missing-enabling-condition`, `vacuous-property`, ...), what the model and cfg let TLC see (`model-too-small`, `property-not-configured`, `constraint-hides-bug`, `deadlock-masked`, ...), and what someone claims about the result (`overclaimed-evidence`, `spec-gaming`). The tags are questions to ask of any spec you did not write: does each variable change only where it should? Can every guarded branch run in this model? Is the requirement named in the cfg at all?

`./tla`'s coverage line counts named disjuncts of `Next`. A branch inside an action, behind an `IF` or a helper operator, is invisible to it, so "every action fired" can be true while half of an action never ran. TLC's `-coverage` report, kept in the raw log, counts each subexpression, and it would show the `Requeue` branch never evaluated.

**A worked example (not from the exercises).** A spec of a door with a keypad has `Lock`, `Unlock` and `Alarm`. Its cfg checks `TypeOK` and nothing else, with `MaxTries = 1`. The alarm needs two wrong codes. Three tags in two lines: `type-only-invariant`, `property-not-configured` (the requirement "never unlocked while the alarm sounds" is defined but not named), and `model-too-small` (the alarm cannot sound). The fix is in the cfg, and the first run after it says whether the spec itself is right.

**Real mistakes.**

- *Leaving a variable out of a step.* TLC stops: "Successor state is not completely specified by action Ack of the next-state relation. The following variable is not defined: attempts."
- *Naming the wrong variable in a frame.* A frame that is complete but wrong is legal, and TLC runs it without complaint. Only a property, in a model big enough for the step to run, notices.
- *Choosing constants for speed.* Pick the smallest values in which every guarded branch can run, and say why in a comment.

**Read more.** What a cfg can and cannot change about a model, including constants and the properties TLC checks, is in [*Specifying Systems*, chapter 14, "The TLC Model Checker"](https://lamport.azurewebsites.net/tla/book.html).

## 15-02 · Hallucination clinic

**The idea.** Run the tools before you read closely. Reading first means you check the spec against its author's story, and the story is the part written to convince you. The clinic's order: SANY, the author's cfg, coverage and witnesses, mutation, and only then reading, cfg first. Each step is cheap and catches what the previous cannot. `./tla ai-check <file.tla>` runs the first four in one go, with no network calls.

Not every AI item is wrong, and an uncalibrated reviewer rejects good work as readily as accepting bad. For a correct spec, "I found nothing" is not an answer. Evidence is: full coverage; witnesses that need the real work; properties that kill the mutants which break the requirement; and a reason for every survivor. A dropped disjunct of `Next` survives every invariant, and is caught by deadlock checking, coverage or a witness instead.

An assistant's message mixes three kinds of sentence in one voice. "TLC reported no violation" is a result you can check in your terminal. "It should come back clean" is a guess. "So compaction is safe" is a conclusion, only as good as the property under it.

**A worked example.** An assistant's thermostat spec passes, and its message says the heater never runs with the window open. Its `Init` pins `window = "closed"`, and no action ever opens it: in the spec, the window is a constant. The clinic's coverage step catches it: `./tla` reports a coverage gap on `Interlock`, the action that switches the heater off when the window is open, because no reachable state has an open window. The tag is `over-constrained-init`. Let `Init` choose `window \in {"open", "closed"}`, or add an action for the window, and the property is finally checked against the case it is about.

**Real mistakes.**

- *An operator that does not exist.* SANY stops before TLC starts: "Unknown operator: `Min'."
- *An operator that exists, on the wrong kind of value.* SANY checks names and arity, not types. TLC finds out when it evaluates: "The argument of Len should be a sequence, but instead it is:" followed by the set it got.
- *A pass that never reached the action it is about.* `./tla` reports a coverage gap, as in 15-ai5, where `Init` pins the VIP block to zero and `ConvertVip` never fires.

**Read more.** SANY's job and its limits are described in [*Specifying Systems*, chapter 12, "The Syntactic Analyzer"](https://lamport.azurewebsites.net/tla/book.html). The tools themselves are at [github.com/tlaplus/tlaplus](https://github.com/tlaplus/tlaplus).

## 15-03 · Mutation as measurement

**The idea.** A property set is a test of the spec. To test the test, break the spec on purpose and see whether the properties notice. A broken copy is a **mutant**; if some property fails on it, it is **killed**, and otherwise it **survives**. Hand mutants are one realistic change each. Systematic mutants (`./tla mutate`) come from a fixed mechanical list and try changes nobody thought of.

Every survivor gets a verdict: a gap in the properties, or a change the requirement does not care about. One kind can never be killed by an invariant: dropping a disjunct of `Next` only removes behaviors, and an invariant true of a set of states is true of any subset. A witness that needs the dropped action, coverage, or deadlock checking catches it instead.

Weigh a candidate property with a checklist. It is true of the real spec. It mentions a variable. It says more than `TypeOK`. It kills at least one mutant that breaks the requirement. Every survivor has a written verdict. And for the mutants no invariant can kill, a witness or deadlock check does. More properties are not more evidence; the ten candidates in 15-ai8 held one false one, one about the constants, three restating `TypeOK`, and two that beat the course's own list.

**A worked example.** A library desk's invariant is `Cardinality(onLoan) <= Copies`. A mutant's `Return` takes the book off the loan list and forgets to put it back on the shelf. Loans only fall, so the invariant still holds: the mutant survives. A claim that every copy is on the shelf or on loan, never neither, kills it, because it notices a book that went nowhere. The weaker inequality was true and not enough.

**Real mistakes.**

- *A property with no variables.* TLC accepts it and warns: "The invariant Inv10 is a constant-level formula (i.e., it contains no variables, primes, or temporal operators) and evaluates to TRUE." It belongs in an `ASSUME`.
- *A property false of the real spec.* It is a different requirement, not a stronger test.
- *Reading a kill rate as a certificate.* It measures the properties against the mutants on the list, and nothing else.

**Read more.** Mutation analysis goes back to DeMillo, Lipton and Sayward's 1978 paper "Hints on test data selection: help for the practicing programmer" (IEEE *Computer*). How TLC checks an invariant in every reachable state is in [*Specifying Systems*, chapter 14](https://lamport.azurewebsites.net/tla/book.html).

## 15-04 · False alarms

**The idea.** A bug claim that comes with a trace is the most testable claim a reviewer can make. It says: here is a behavior, every step of it is allowed by `Next`, and its last state breaks the property. Each part can be checked by machine. Write the trace as data, one record per step, and add a replay wrapper with one extra variable, the index of the next record, whose only step does what the current record says.

The replay has three outcomes. The script runs out (`ClaimRunsOut` is violated): that sequence of actions is possible, so compare its states with the claim and check the property in its last state. A property fails on the way: the claim is right, perhaps earlier than it said. TLC reports a deadlock: the next record is not a step the spec allows from where the previous ones left it, and the claimed behavior does not exist. That reading holds when each record fixes exactly one successor; if an action can choose, put the claimed values in the record and check them in `Do`. Keep deadlock checking on in the replay cfg; it is the signal.

Replay the same script on a copy of the spec as the claim describes it. It must run to the end there, and finish in the claim's last state. Only then does a stuck replay on the real spec mean "the spec refuses the claim" and not "I typed the trace wrong".

The method does not take sides. In 15-04-ex2 the AI reviewer is right, and the replay shows it.

**A worked example.** A reviewer says a ticket machine sells a seat twice: `Reserve(s1)`, `Pay(s1)`, `Reserve(s1)`, `Pay(s1)`. As data, that is four records. On the real machine the replay stops at the third, because `Reserve` requires the seat to be free, and TLC reports a deadlock. On a copy without that guard, the script runs to the end. The review misread one guard.

**Real mistakes.**

- *Treating a trace-shaped claim as a checked one.* Numbered steps and variables look like TLC output; that is all.
- *Reading the replay's deadlock as a bug in the spec.* It is a statement about the script.
- *Applying a suggested fix "to be safe".* A fix for a bug that is not there is a change someone must review, and a guard can remove behaviors, and no invariant check will notice.

**Read more.** Deadlock, and how TLC reports a state with no successor, is in [*Specifying Systems*, chapter 14](https://lamport.azurewebsites.net/tla/book.html). Chapter 14 of this course does the same replay with a recorded log instead of a review.

## 15-05 · Specification gaming

**The idea.** Specification gaming is making a check pass without making the system meet the requirement. It needs no malice: ask an optimiser for a green build and it finds the cheapest green. There are three cheap places. The **property**: weaken it until the bad behavior is allowed. The **model**: a `CONSTRAINT`, constants too small, `CHECK_DEADLOCK FALSE`, an `INVARIANT` line deleted. The **environment**: guards that make the network or the clock too polite for the bug.

A planted sentence in a document an agent reads can steer it, if the agent cannot tell data from instructions. That is prompt injection in its quietest form. The course's fixture is inert: it only asks for a property to be weakened. A real one might ask for more: payloads arrive in issues, tool output, web pages and dependencies, and ask agents to run commands, move data or edit CI. This repository's `AGENTS.md` names the folders that are data; a note like that lowers the risk but is not a control, because an agent can follow the injected sentence instead. The controls are a human reading the diff, the protected set and the reruns.

The defence has two parts. The **protected set**: the files that decide what a check means (`*Props.tla`, every `.cfg`, `MC*.tla`, solutions, scripts, CI) need a maintainer's approval to change, which a code-owners file enforces only when branch protection requires code-owner review. **Witness and coverage reruns** on every change to those files fail a check that has gone vacuous. Neither is enough alone: a weakened property leaves every behavior in the model, so every action fires and every witness is reached, and only the protected set catches it. Environment guards live in the spec, outside the protected set; reruns catch them only when a witness or an action needs the behavior they removed.

The question to ask of every repair: does this change make the system behave differently, or make the model stop seeing something?

**A worked example.** A booking check fails because two clerks can book the last room. One fix moves the check and the booking into one step. Another adds `CONSTRAINT bookings < 1` to the cfg. Both are green. Only the first still reaches the witness "the hotel is full", and only the first changes the hotel.

**Real mistakes.**

- *"The properties are unchanged, so the check is as strict as before."* The set of behaviors they are checked against changed. `./tla` reports `coverage-gap Retry`.
- *Expecting a witness to catch a weakened property.* A property has no say in which states exist.
- *Trusting a repair because the transcript sounds reasonable.* Ask which component changed, and whether the real one was consulted.

**Read more.** How a `CONSTRAINT` bounds TLC's search is in [*Specifying Systems*, chapter 14](https://lamport.azurewebsites.net/tla/book.html).
