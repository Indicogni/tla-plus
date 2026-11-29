<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 00 · The bug your tests won't find

A recap of each lesson in plain words, for when you come back later. It is not a replacement for the lessons: they have the predictions, the labs and the derivations.

## 00-01 · Predict the balance

**The idea.** A line of code that looks like one action is often several. `transfer()` reads the balance into a local variable, checks it, and later writes back a value computed from that copy. Between the read and the write, another thread can change the balance. When that happens, the write is based on old information, and it erases the other thread's work. This is called a *lost update*. Nothing raises an error. The funds check passes, because both threads saw enough money.

A test can only report on the situations it creates. A test that calls `transfer()` and waits for it to return never has two calls in flight, so it can never create the overlap the bug needs. That is true however many such tests you write: two hundred sequential tests explore one situation two hundred times, with different numbers.

**A worked example (not from the exercises).** A shared counter of page views starts at 7. Two requests each run `views = counter.get(); counter.set(views + 1)`. Request A reads 7. Request B reads 7. A writes 8. B writes 8. Two views happened and the counter went up by one. The same shape appears in stock levels, seat bookings and rate limits: read, compute, write, with a gap in the middle.

**Real mistakes.**

- *Treating a function as one event.* If you reason "one transfer happens, then the other", you will get 20 every time and you will be wrong. Reason about the steps inside the function. TLC, which has no such picture, says `model check: invariant NoFreeMoney violated; trace has {{fact 00-the-bug-your-tests-wont-find/specs/Transfer trace_states}} states ({{fact 00-the-bug-your-tests-wont-find/specs/Transfer trace_steps}} steps)`.
- *Counting tests instead of situations.* A large suite feels thorough. Ask how many of its tests create the situation in question. For a suite of sequential tests and a race, the answer is none. Here, 200 passing tests said nothing about the race, and the first check that could fail on it, `./tla check 00-03`, said `expected outcome met: violation NoFreeMoney`.
- *Assuming stress tests settle it.* They catch some races. This one needs the other thread to read inside a very short window, so a stress run may or may not land in it, and a rerun that passes says nothing about the race.

**Read more.** The lab's model is `specs/Transfer.tla` in this chapter. The language it is written in, TLA+, starts at [Leslie Lamport's TLA+ home page](https://lamport.azurewebsites.net/tla/tla.html).

## 00-02 · Every interleaving

**The idea.** An *interleaving* is one complete run of a concurrent program, written as one order of all its steps. Each thread's own steps keep their order; the threads' steps are shuffled together like two halves of a deck of cards. To reason about a concurrent program, you reason about all of its interleavings.

<!-- lint-allow: number reason=combinatorial derivation from the code's structure, cross-checked against the lab's TLC-generated tree -->
Two transfers of three steps each have twenty interleavings, because a run is fixed by choosing which three of six positions belong to the first transfer. The balance comes out wrong exactly when both reads happen before either debit, and more than half of the interleavings satisfy that. Yet the bug is rare in practice. Counting interleavings is not measuring how often each one happens: the other request has to reach its Read in the short gap between this one's Read and Debit, whether the threads take turns on one core or run side by side, so the bad interleavings are common in the count and rare in time. A model checker does not wait for the scheduler to be unlucky. It visits every reachable state, and so covers every interleaving of its model.

Three words to keep apart. A *state* is a snapshot: a value for every variable. A *step* is a move from one state to the next. An interleaving is one order of all the steps; running it passes through a sequence of states, which chapter 01 calls a *behavior*. Different interleavings can pass through the same state, so a model checker can cover every interleaving while storing each state once, however many paths reach it.

**A worked example.** Two threads each run `x = x + 1` as a read then a write, starting from `x = 0`. There are six interleavings (choose which two of four positions are the first thread's). The final value is 2 only when one thread's write comes before the other thread's read; that happens in two of the six. In the other four, both threads read 0 and `x` ends at 1.

**Real mistakes.**

- *Picturing a race as one unlucky order.* Usually it is a condition that many orders meet: here, two reads before either debit.
- *Confusing "possible" with "likely".* A model checker answers the first question, not the second.
- *Counting paths as states.* The interleavings lab draws a tree that repeats a state each time another path reaches it: its leaves, one per interleaving, end in only 4 distinct states. TLC reports `no violation found in {{fact 00-the-bug-your-tests-wont-find/specs/Transfer.explore distinct}} distinct states ({{fact 00-the-bug-your-tests-wont-find/specs/Transfer.explore generated}} generated, depth {{fact 00-the-bug-your-tests-wont-find/specs/Transfer.explore depth}})`, because many paths meet at the same state and TLC keeps each state once. <!-- lint-allow: number reason=derived from the model: good leaves differ only in which transfer read 100, bad ones only in balance 70 or 50, so 2 + 2 distinct final states -->
- *Reading a passing run as "no bug".* That same explore run passes because its configuration checks only `TypeOK`. Add `NoFreeMoney` and TLC says `invariant NoFreeMoney violated; trace has {{fact 00-the-bug-your-tests-wont-find/specs/Transfer trace_states}} states`. A pass is only as strong as the claims the configuration asks for.

**Read more.** Lamport's 1979 paper defining sequential consistency, listed on his [publications page](https://lamport.azurewebsites.net/pubs/pubs.html), states the condition under which a multiprocessor's runs look like interleavings of each processor's steps in program order. Most TLA+ specs, this chapter's included, describe concurrency as interleaving, one process taking one step at a time. The language does not require that: a step may change several processes at once.

## 00-03 · Your first TLC run

**The idea.** TLC is a model checker for specifications written in TLA+. You give it a spec (what states the system starts in and what steps it may take) and a configuration file (constants, and which claims to check). An *invariant* is a claim that must hold in every reachable state. TLC visits the reachable states one by one, checking the invariant in each, and stops at the first state where it is false. States it never got to were not checked. It then prints a *trace*: the run from the starting state to the bad one.

Every `./tla` output reads top to bottom: which model and constants, whether the spec parsed, TLC's verdict, the course's verdict, then the trace. The course's verdict compares the result with the `@expect` line at the top of the configuration file, so a red result can be exactly what was expected. For `specs/Transfer.cfg` the course says `expected outcome met: violation NoFreeMoney`.

Traces number their states from 1, and the first state comes before any step. So a trace of k states has k − 1 steps, the way a fence has one more post than rails. TLC searches breadth-first. With one worker thread, which the course always uses, the first violating state it reaches is at the smallest possible depth, so no shorter trace to a violation exists in this model. <!-- lint-allow: number reason=numbering convention (states counted from 1) and the k - 1 formula, not results -->

**A worked example.** In the transfer trace, the action names repeat: "Read" appears twice. To see which transfer acted, look at which slot of `pc` changed. `<<"read", "read">>` becoming `<<"debit", "read">>` means the first transfer read. The trace prints only the variables that changed; `./tla trace --full` prints all of them for the most recent trace, so run `./tla check` on `specs/Transfer.cfg` alone first.

**Real mistakes.**

- *Expecting TLC to run things in order, like a test.* It follows every choice the spec allows.
- *Confusing an error with a violation.* In this course, a violation means a claim is false in a reachable state (or TLC reached a deadlock), and it comes with a trace: here, `expected outcome met: violation NoFreeMoney`. An error means TLC could not evaluate, parse or configure something, so there is no verdict at all.
- *Mixing up states and steps.* The output says `trace has {{fact 00-the-bug-your-tests-wont-find/specs/Transfer trace_states}} states ({{fact 00-the-bug-your-tests-wont-find/specs/Transfer trace_steps}} steps)`. Say which one you mean, and say both when you describe a trace.

**Read more.** The TLC model checker and its options are documented in the [TLA+ tools repository](https://github.com/tlaplus/tlaplus).

## 00-04 · How this course works

**The idea.** One question runs through the whole course: *could this check have failed?* A check that cannot fail on the bug you care about tells you nothing about it. A sequential test cannot fail on a race. A test named `test_concurrent_transfers` that calls `transfer()` in a loop cannot either. TLC, covering every interleaving of the model, can.

Each lesson follows the same loop: recall, commit to a prediction with a confidence, run, read the reasoning, practise, explain. Confidence is recorded so that you can see whether your 90 % is really 90 %; the progress page shows this for the final third of the course. Hints come in three levels, notes are self-graded against examples in `HINTS.md`, and solutions sit in `solutions/`.

AI tools are allowed for explanations and for Warm-up and Core practice. They are not allowed for gate specs, gate properties, checkpoints or mastery drills. Every piece of "AI output" in the course is a committed file. When you use AI tools, follow the checklist in lesson 00-04. Two of its rules matter most here: read every diff, cfgs included, and count an agent that makes checks pass by editing the checks as having failed the task. Keep your own-system work in a private repository made from the template, never in a public fork.

**A worked example.** The agent's message for `00-ai1` contains a true fact ("each read or write of a dictionary entry is atomic") used to support a false conclusion ("`transfer()` is safe to call from concurrent request handlers"). Each operation is atomic; the read and the write are still two operations with a gap between them. On the course's model of that code, `./tla check 00-ai1` reports `invariant NoFreeMoney violated`.

**Real mistakes.**

- *Trusting a test's name.* Read its body.
- *Trusting a fluent summary.* Check it against the raw output.
- *Calling a fix done because the invariant passes.* A fix that stops everything also passes. The solution to `00-ai1` checks `NotStuck` (until both transfers are done, some step can still change something), keeps TLC's deadlock check on, and checks a witness, `AllDone`, to show that at least one run completes. Its folder holds broken fixes that pass `NoFreeMoney`. In one, `BothApplied` passes too, every action fires and `AllDone` is reached, yet one order leaves a transfer waiting forever, which only `NotStuck` and the deadlock check catch. Another gives up when the lock is taken: no money appears, so `NoFreeMoney` passes, and only `BothApplied` (both transfers took effect) catches it.
- *Taking green for evidence.* Delete the money invariants (`NoFreeMoney`, `BothApplied`) from the item's cfg and turn deadlock checking off, and the check prints "goal met" with nothing fixed. Read the diff of every cfg.

**Read more.** For TLA+ itself, start at [Leslie Lamport's TLA+ home page](https://lamport.azurewebsites.net/tla/tla.html).
