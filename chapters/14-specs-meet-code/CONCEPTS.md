<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 14 · Specs meet code

A recap of each lesson in plain words, for when you come back later. It is not a replacement for the lessons: they have the predictions, the runs and the derivations. The messages quoted here are the real ones, from the course's generated output on the pinned tools.

## 14-01 · What to log

**The idea.** Trace validation asks one question about one run: can the spec explain this run's log, record by record, in order? A model check never touches your code; a replay checks your code, one logged run at a time. So the first design decision is not TLA+ at all. It is the logging plan: which events the code writes down, with which fields, at which moment.

Three rules produce a good plan. **Log every step the spec has a name for**, including the environment's: a crash is not something the code decides, but the spec has a `Crash` action, so the log needs a crash record (written by whatever notices it, such as the supervisor that restarts the process). **Log at the moment the effect becomes visible** to someone else: for a put, when the client is told "ok", after the value is durable. That record sits inside the operation's interval, from call to reply, and its place in the log orders it against the other records. Herlihy and Wing's linearizability asks each operation to appear to take effect at one instant between call and reply, usually called its linearization point; for a single-threaded store like `kv.py`, the "ok" is a safe stand-in for it. Log earlier, and a crash in between makes the log claim a put that never happened; later, and it hides one that did. **Log what the step needs and the outputs you want checked**: a put's key and value, a read's returned value. A field no matcher reads is free to log and does nothing.

Some records have no action in the spec: a buffer flush, a cache eviction. The TraceSpec still has to match them, with a step that changes none of the spec's variables, a stuttering step of the contract. A record with no matcher ends the replay.

**A worked example (not from the exercises).** A job queue's spec has `Enqueue`, `Claim` and `Complete`. The worker logs `claim` when it takes a job off the queue, `heartbeat` every few seconds while it works, and `complete` when the result is stored. `heartbeat` has no action in the spec, so its matcher changes nothing and moves the index on. `complete` must be logged after the result is stored, not when work finishes, or a crash between the two puts a completion in the log that the queue never saw.

**Real mistakes.**

- *No matcher for an internal event.* `specs/KVTraceNoFlush.cfg` stops at the first flush: "entry 5 of 17 is the first it cannot match (trace-rejected at=5)".
- *Logging before the effect.* The replay then checks the story the code told, not what it did. No tool reports this; review the plan.
- *Logging a read without its value.* The read is the only moment the code shows its state. Without the value, a lost write stays invisible.

<!-- lint-allow: number reason=publication years in citations, not counts -->
**Read more.** The moment an operation appears to take effect is defined in Herlihy and Wing, [*Linearizability: A Correctness Condition for Concurrent Objects*](https://doi.org/10.1145/78969.78972) (1990). Cirstea, Kuppe, Loillier and Merz, [*Validating Traces of Distributed Programs Against TLA+ Specifications*](https://arxiv.org/abs/2404.16075) (2024), describes trace validation with TLC on real systems.

## 14-02 · TraceSpec

**The idea.** `./tla` turns the log into a module, `TraceLog`, whose one definition is `Trace`, a sequence of records. A TraceSpec has four pieces: the spec's variables plus a counter `l` of records matched, starting at 0; `Entry == Trace[l + 1]`, the next record; one matcher per record type, each "this record is next" plus "its fields are values the spec knows" plus "the spec takes this step" plus `l' = l + 1`; and the acceptance check `TraceUnfinished == l < Len(Trace)`.

<!-- lint-allow: number reason=the initial value of l and the general level rule, not counts from a run -->
Acceptance is an existence question: is there a behavior that reaches the end of the log? TLC answers existence questions through counterexamples, so you claim "no behavior gets there" and hope to be wrong. A violation of `TraceUnfinished` is the acceptance. When there is no violation, the depth TLC reports is the first record no behavior can match, because the state at level `j` has matched `j - 1` records. That holds only because `l` starts at 0 and every step adds exactly one.

Deadlock checking is off in every trace cfg: every path TLC explores reaches a state with no successor under `Next`, at the end of the log or at the first unmatched record, and both are verdicts.

<!-- lint-allow: number reason=a hypothetical three-record log worked by hand from the level rule; no run is quoted -->
**A worked example.** A log of three records, all matchable. TLC finds a state with `l = 3 = Len(Trace)` at level 4, reports `TraceUnfinished` violated with a trace of four states, and `./tla` reports `trace-accepted`. If record 2 could not be matched, TLC would find no violation, with depth 2.

**Real mistakes.**

- *No acceptance check, deadlock checking on.* `specs/KVTrace.deadlock.cfg` reports a deadlock, with a trace exactly as long as the accepted replay's: the same states as the accepted run, in the wrong words.
- *Reading `Entry` before checking `l < Len(Trace)`.* TLC evaluates conjuncts in order, and `Trace[Len(Trace) + 1]` does not exist.
- *Reading the next record as `Trace[l]`, with `l` starting at 1, and keeping `l < Len(Trace)`.* Acceptance then fires one record early, and the last record is never checked. That is this chapter's review.

**Read more.** Sequences and records are introduced in the first part of [*Specifying Systems*](https://lamport.azurewebsites.net/tla/book.html), and how TLC evaluates actions conjunct by conjunct is in its chapter 14, "The TLC Model Checker".

## 14-03 · Validate a small key-value store, find the first divergence

**The idea.** A rejected replay reports the first record the spec cannot explain. That is rarely where the bug is. Three moments are worth separating: the defect is exercised (a put acknowledged before it is durable), the damage happens (a crash empties the buffer), and the damage shows (a later read returns the old value). A replay reports the third. Read backwards from it to the last record that touched the same data, and only then open the code.

A divergence is a disagreement between the log and the TraceSpec, not a verdict on blame. Three things can be wrong: the code, the contract, or the bridge between them (the matchers and the logging). A hand-written matcher that disagrees with the spec produces a divergence just as real as a bug in the code. Changing the contract can be right, but it is the owner's decision, made in its own pull request, never a way to turn a replay green.

`./tla validate` prints, after a rejection, the record it could not match and the spec's state immediately before it. The invariant `l < Len(Trace) => ENABLED Next` gives the same information inside `./tla check`: its counterexample is the longest prefix the spec can follow, when every step is forced by its record, as in `KVTrace`. With unlogged values the replay branches, and a branch that guessed wrong violates the invariant early even when another branch accepts the whole log.

**A worked example.** A cache logs `set k 7`, then `evict k`, then `get k 7`. The spec says a get after an eviction misses. The replay rejects the get. The defect might be in the eviction (it did not evict), in the get (it read a stale copy), or in the matcher for `evict` (it was written to change nothing). The record that diverged is the same in all three cases.

**Real mistakes.**

- *Blaming the crash record.* The seed 3 replay does not stop at the crash, because `KVStore` allows a crash there. It stops at record 6, the read: "entry 6 of 16 is the first it cannot match (trace-rejected at=6)".
- *Blaming the code for a matcher's mistake.* Exercise 14-03-ex1.
- *Weakening the contract to make a replay pass.* Exercise 14-03-ex2 does it on purpose, as the owner, and keeps a log that the weaker contract still rejects.

**Read more.** Davis, Hirschhorn and Schvimer, [*eXtreme Modelling in Practice*](https://arxiv.org/abs/2006.00915) (2020), reports a database team's attempt to check traces from their server against a TLA+ spec. They found it impractical against a highly abstract spec, and explain why.

## 14-04 · What traces cannot see

**The idea.** A replay is evidence about one run, through what the matchers compare. Every trace validation has four blind spots. **What you logged but did not check**: a matcher that ignores a field accepts any value in it. **What you did not log**: a missing value forces the matcher to admit every value the spec allows, so a wrong run can be explained by some right one, unless a later record reveals the value. **Runs that did not happen**: a single-threaded scheduler produces one interleaving per seed, and a crash one step later might have shown a bug this run hid. **Faults that were never injected**: a workload with no crash never tests recovery.

The honest sentence after an acceptance names the run, the TraceSpec and the coverage: "the seed 1 run of `kv.py` can be explained step by step by `KVStore`, through a TraceSpec that checks puts and reads, and every matcher fired." Coverage (which matchers fired) is the cheapest measure of what a log exercised. Many seeds reach more paths. A model check of the spec covers everything the spec allows within the model's constants (for the lease, two clients and `MaxTime = 5`), and none of the code.

**A worked example.** A payment service logs `charge` with the order id but not the amount. The replay accepts every log, including one from a build that charges twice the price, because the matcher must allow any amount. Adding the amount to the log record, and one equation to the matcher, turns that build's logs red.

**Real mistakes.**

- *Trusting the log to speak for itself.* `specs/KVTraceBlind.cfg` drops the value comparison from `MatchGet` and accepts the seed 3 run that lost data.
- *Reading a field the record does not have.* With values unlogged, the starter of 14-04-ex1 stops: "TLC threw an unexpected exception", and the raw log says "Attempted to select nonexistent field "v" from the record".
- *Calling an acceptance a property of the code.* The seed 1 run lost an acknowledged put and was accepted, because no later record could tell.

**Read more.** The trace validation paper by Cirstea, Kuppe, Loillier and Merz ([arXiv 2404.16075](https://arxiv.org/abs/2404.16075)) discusses logs that record only part of the state, and how a TraceSpec fills in the rest with nondeterminism.

## 14-05 · What a contract contains

**The idea.** A contract in this course is three files and an acceptance test. The spec (`LeaseKV.tla`) says what the system may do. The properties (`LeaseKVProps.tla`) say what must always be true of it, stated over the spec's variables. `CONTRACT.md` says what is in scope, the interface, the logging plan, how acceptance works, and who may change what. The owner's TraceSpec, with its cfgs, is the acceptance test. The owner of the service owns all of them; an implementation's pull request changes implementation files only.

The spec and the properties check each other. A change to the spec, however well meant, runs against properties that did not move with it. That only works if the properties do not restate the actions. `[][\A c : Renew(c) => Valid(c)]_vars` is true by `Renew`'s own guard and constrains nothing; a spec that renews late is not making `Renew` steps at all, by definition. State the requirement over the variables, as the change a step makes, so that it applies whatever the actions are called. Then break the spec on purpose and watch the property fail.

Where a comment in the spec and a formula disagree, the formula is the contract. Comments drift.

**A worked example (not from the exercises).** A connection pool's owner writes the property `\A s \in Servers : open[s] <= Cap`: no database server ever has more than `Cap` connections open. A contributor later changes `Connect` to allow "a temporary overflow of one, while an idle connection is being closed". The owner's property, unchanged, fails on the new spec as soon as a server is full and a client connects, and the change becomes a conversation about the requirement instead of a silent drift.

**Real mistakes.**

- *A property true by definition.* `specs/MCLeaseKVLateRenew.draft.cfg` passes on the late-renewal spec with every action firing and both witnesses reached.
- *An action property named as an invariant.* TLC refuses it: "The invariant ... is not a state predicate (one with no primes or temporal operators)."
- *A property left as `TRUE`.* TLC warns that "The invariant LeaseNeverTooLong is a constant-level formula", and nothing is checked.

**Read more.** Leslie Lamport, *Who Builds a House without Drawing Blueprints?* (2015), on why a precise statement of what a system must do comes before the code, listed on his [publications page](https://lamport.azurewebsites.net/pubs/pubs.html). How TLC checks a property of the form `[][A]_v` is in [*Specifying Systems*](https://lamport.azurewebsites.net/tla/book.html), chapter 14.

## 14-06 · Three implementations, one contract

**The idea.** Implementations written from the same contract can still differ from it. In this chapter A follows the formulas, B invents its own renewal rule, and C implements a comment instead of the formula. (D, in the AI item, refuses a release the formula grants.) The owner's TraceSpec rejects B on seed 8 and accepts C, because no client in that run wrote after its lease ran out; seed 4 has such a write, and rejects C. One seed catches one bug.

**Same-source failure** is an implementation and the check that accepts it, both derived from the same understanding, so that a misunderstanding passes through both. The agent's own TraceSpec accepts B, because it restates the same reading of "renew". It is not special to agents; a developer who writes code and its tests in one sitting does the same. The defence is a check from somewhere else: the owner's spec and properties, a TraceSpec whose matchers use the spec's own actions and guards, the owner's properties running during every replay as a net, and a rule that implementations never edit any of these.

A refusal matcher that checks only "nothing changed" accepts a server that refuses everything, and no property over the variables can object to a step that changes nothing. Only the owner's refusal matchers, which require that the spec could not have granted the request, catch it.

In a team: the owner writes the contract and checks the properties with witnesses and coverage; implementers run the acceptance test as often as they like; CI runs `./tla validate` over a list of seeds and every fixture with networking disabled; changes to the contract go to the owner in their own pull request.

**A worked example.** A team asks an assistant for a retry wrapper and its tests. The tests retry three times because the wrapper does. The requirement said "retry idempotent requests only". Both pass; both are wrong; a test written from the requirement would have sent one non-idempotent request.

**Real mistakes.**

- *Shipping on one green seed.* `specs/LeaseKVTrace.c8.cfg` accepts C; `specs/LeaseKVTrace.c4.cfg` rejects it.
- *Letting the implementer supply the acceptance test.* `AgentLeaseTrace` accepts B's seed 8 log, which the owner's rejects.
- *Fixing CI by editing the check.* An agent that does it has failed the task, however green the result.

**Read more.** The industrial experience in Davis, Hirschhorn and Schvimer, [*eXtreme Modelling in Practice*](https://arxiv.org/abs/2006.00915) (2020), and the method and case studies in Cirstea et al., [arXiv 2404.16075](https://arxiv.org/abs/2404.16075).
