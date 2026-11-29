<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
<!-- lint-allow: number reason=the chapter number in the title, not a count -->
# Concepts: 12 · Taming the state space, choosing your evidence

A recap of each lesson in plain words, for when you come back later. It is not a replacement for the lessons: they have the predictions, the runs and the derivations. The messages quoted here are the real ones, from the course's generated output on the pinned tools.

## 12-01 · Inside TLC

**The idea.** TLC's model checking is breadth-first search with two data structures: a set of *fingerprints*, one 64-bit hash per distinct state it has found, and a *queue* of states found but not yet explored. It takes a state off the queue, computes every successor `Next` allows, and looks up each successor's fingerprint. A new one goes into the set, and TLC checks the invariants in that state and queues it; a state whose fingerprint is already known is dropped unchecked. Because states leave the queue in order of distance from the start, the first invariant violation found with one worker is at the smallest depth, and the printed trace is a shortest one. <!-- lint-allow: number reason=the size of TLC's fingerprint, a property of the tool, not a result -->

Fingerprints are small, which is why TLC can remember millions of states. The price is a tiny chance that two different states share a fingerprint; the second is then never explored. When a breadth-first run finishes without finding an error, the raw log ends with TLC's estimate of that chance; a run that stops at a violation, and a simulation run, print none.

An invariant is a claim about one state, so it fits the loop exactly. A liveness property is refuted by a loop of states, a lasso, so TLC needs the graph's edges too. A liveness check builds the same state graph, which is why its distinct and generated counts match the safety run's, then searches the graph combined with an automaton for the negated property for a fair loop. That second phase costs memory and time the summary line does not show. Hence two cfgs: a fast safety cfg that can use reductions, and a liveness cfg that carries the fairness the property needs.

**A worked example.** A job queue has three workers. The safety cfg checks "no job is held by two workers" with a symmetry set over the workers. The liveness cfg checks "every job is eventually done" under weak fairness on each worker, with no symmetry. If the liveness check runs out of memory on a large model, the safety result still stands on its own.

**Real mistakes.**

- *Reading equal counts as equal cost.* Both runs report the same numbers; the raw log of the liveness run has an extra phase, whose final search starts at "Checking temporal properties for the complete state space".
- *Putting fairness in the safety cfg.* It changes no invariant result and blurs what was assumed.

**Read more.** How TLC computes states and checks temporal properties is in [*Specifying Systems*, chapter 14](https://lamport.azurewebsites.net/tla/book.html). TLC's options, including `-fp` and `-workers`, are documented in the [tlaplus repository](https://github.com/tlaplus/tlaplus).

## 12-02 · Predict the growth curve

**The idea.** A state is a value for every variable, so the number of reachable states grows with the number of reachable *combinations*. Each extra participant of a protocol multiplies the count by roughly the same factor: growth per component is exponential. Interleavings add nothing, because TLC stores each state once however many orders reach it.

A variable that only grows, such as a step counter or an audit log, makes the reachable set infinite. Three tools make a model finite, and each changes the question:

- A *state constraint*, `CONSTRAINT P`, stops TLC from exploring beyond states where `P` is false. It removes behaviors, and the violations on them. TLC still checks the invariants in the first state past the constraint, so a trace can show one.
- A *view*, `VIEW E`, makes TLC fingerprint `E` instead of the whole state. It is sound when the dropped variables cannot affect any action, any later value of the kept variables, or any checked property.
- An *action constraint*, `ACTION_CONSTRAINT A`, stops TLC from exploring through any step for which `A` is false. It answers a smaller question, such as "is it consistent when nobody gives up?" As with a state constraint, TLC still checks the invariants in the successor of a rejected step (`AuditedCommit.offpath.cfg`); it only does not explore from it.

**A worked example.** A cache spec keeps a hit counter for the dashboard and an eviction rule that never reads it. `VIEW << cache, pending >>` merges states that differ only in the counter and loses nothing. Add a rule that evicts after ten hits, and the same view would hide behaviors.

**Real mistakes.**

- *A cap that checks almost nothing.* `AuditedCommit.capped.cfg` reports "expected outcome met: coverage-gap LearnCommit": three events are never enough for a commit to reach anyone.
- *A view that drops a variable a guard reads.* A view on `AuditedCommit` that dropped `sent` would merge states with different futures, because `Commit` and both learn actions read it.
- *Extrapolating linearly.* Two points of an exponential curve, joined by a straight line, predict far too few states.

**Read more.** `CONSTRAINT`, `ACTION_CONSTRAINT` and `VIEW` are described in *Specifying Systems*, chapter 14, and in the TLC documentation in the [tlaplus repository](https://github.com/tlaplus/tlaplus). Jim Gray's *Notes on Data Base Operating Systems* (1978) is a classic early description of two-phase commit; this chapter's version, its names and its constants are the course's own.

## 12-03 · Symmetry and its traps

**The idea.** A `SYMMETRY` set tells TLC that permuting some model values maps every reachable state to one that is just as reachable and just as good or bad. TLC then explores one state per *orbit*. It is a claim you make; TLC does not check it. It is sound for invariants when the permutation maps initial states to initial states and allowed steps to allowed steps, and leaves every checked property unchanged. A constant, an action or a property that names one of the values breaks it. Before you add a `SYMMETRY` line, search the cfg, the spec and every property and witness for a place where one element is named on its own; one is enough. The reason one named element hides a bug: TLC checks the invariants only in a state whose fingerprint is new, and with symmetry the fingerprint belongs to the whole orbit, so a bad state that arrives after a good member of its orbit is dropped unchecked.

For liveness it can be unsound even when it is sound for invariants. TLC searches the reduced graph, and a real loop that moves between states of one orbit can become a different loop there, or none, so a fair loop that violates the property can disappear (M17).

**A worked example.** A print server has three printers, one of which, `Colour`, takes only colour jobs. Permuting all printers is unsound, because the rule names one. Permuting the two black-and-white printers is sound for invariants, and can still hide a violation of "every job is eventually printed", so the liveness cfg has no symmetry at all.

**Real mistakes.**

- *Copying a symmetry set to a spec with roles.* `MCTaskBoardRoles.cfg` reports no violation of `ReleaseBySenior`, while the same model without symmetry fails one step from the start.
- *Symmetry in a liveness cfg.* TLC warns: "Declaring symmetry during liveness checking is dangerous. It might cause TLC to miss violations of the stated liveness properties. Please check liveness without symmetry defined." Then `MCRelay.cfg` reports no violation of a property `Relay.cfg` refutes.

**Read more.** Symmetry sets and `Permutations` are in *Specifying Systems*, chapter 14, section on symmetry. The liveness warning is TLC's own.

## 12-04 · Simulation and honest claims

**The idea.** Breadth-first search remembers every state it has seen, so its silence means "no reachable state of this model breaks the invariant". *Simulation* (`-simulate`) builds random behaviors, with a depth limit and a seed, and checks the invariants along each. It keeps no record of what it has seen, so the size of the model barely matters, every violation it reports is real, and its silence means only "none of the behaviors I picked broke it". It cannot say what fraction of the model it covered; read its coverage line.

The *small-scope hypothesis* is the observation that many bugs show up in small instances, because a bug is a bad combination of a few events. It is a reason to start small, never a proof that small is enough: a bug that needs four of something cannot appear in a model with three.

An honest claim names the property, the model and its constants, every reduction, the fairness behind a liveness result, the witnesses reached, and what was not checked. It is long on purpose: each clause is a place where a sceptical reader can check it against the cfg.

**A worked example.** "TLC found no violation of `NoDoubleBooking` in the model with two rooms and three guests, with symmetry over guests, every action firing and `FullHouse` reached. Larger hotels, cancellations after check-in and real network delays were not checked."

**Real mistakes.**

- *Reading a big generated count as coverage.* `RecantingCommit.sim.cfg` reports no violation after tens of thousands of generated states, and a coverage gap: `Commit` never fired, so no behavior reached the part of the model where the bug lives.
- *Claiming the system.* "Consistent holds for our cluster" claims a model nobody checked.

**Read more.** The small-scope hypothesis comes from Daniel Jackson's work on Alloy, described in his book *Software Abstractions* (MIT Press). TLC's `-simulate`, `-depth` and `-seed` options are documented in the [tlaplus repository](https://github.com/tlaplus/tlaplus).

## 12-05 · Reachable versus inductive

**The idea.** `P` is an *invariant* when it holds in every reachable state. `P` is an *inductive invariant* when `Init => P` and every step from any state satisfying `P` leads to a state satisfying `P`. Every inductive invariant is an invariant; not every invariant is inductive (M18). An inductive invariant contains the reachable states and is closed under steps; it may contain unreachable states too.

TLC checks inductiveness with a breadth-first search from every typed state that satisfies `P`: `INIT TypeOK /\ P`, `NEXT Next`, `INVARIANT P`, deadlock checking off. When `P` is closed under steps (and steps keep the types), every successor is already a starting state, so the search stops after one step; when it is not, the first violation is one step from the start. That violation is a *counterexample to induction*: its first state satisfies `P`, and if `P` holds in every reachable state, that first state is unreachable. Strengthen `P` with a conjunct that every reachable state satisfies and that state does not, and repeat. Also check the strengthened `P` from `Init`: the one-step check never tests `Init => P`, so a `P` that passes it can still be false somewhere reachable.

When the typed states are too many to list, simulate from an initial predicate that samples typed states, for example with `RandomSubset` (`MCPetersonInductive.sim.cfg`): plain `INIT TypeOK /\ P` under simulation still lists every typed state first. Or use Apalache: `--init=IndInv --inv=IndInv --length=1`. The one-step check has no depth, but its cost is the number of typed states, which can be far larger than the reachable set.

A strengthening has three jobs: hold initially, survive every step, and imply the requirement. `TRUE` does the first two and is useless; the requirement alone usually does the first and third and fails the second. The conjuncts you add are the reasons the protocol works, written down.

**A worked example.** A counter has `x`, `y` and a flag `pending`. `Inc` raises `x` and sets `pending`, only when it is clear; `Catch` raises `y` and clears it, only when it is set. `y <= x` holds in every reachable state but is not inductive: a typed state with `pending` set and `y = x` breaks it on the next `Catch`. `x = y + (IF pending THEN 1 ELSE 0)` holds initially, survives both steps, and implies `y <= x`.

**Real mistakes.**

- *Expecting an invariant to be inductive.* `MCPetersonInductive.weak.cfg` reports `MutualExclusion` violated after a single step, for an invariant that holds in every reachable state.
- *Expecting the induction check to count the reachable states.* The strong check reports more distinct states than Peterson reaches.

**Read more.** Inductive invariants and their role in proofs are explained in Lamport's [hyperbook](https://lamport.azurewebsites.net/tla/hyperbook.html), and checking one with TLC in his note ["Using TLC to Check Inductive Invariance"](https://lamport.azurewebsites.net/tla/inductive-invariant.pdf). Apalache's inductive-invariant workflow is in the [Apalache documentation](https://apalache-mc.org/). Peterson's algorithm is from Gary L. Peterson, "Myths About the Mutual Exclusion Problem" (1981); this model and its names are the course's own.

## 12-06 · Choosing your evidence

**The idea.** Every method leaves a bound, and every claim should name its row of the evidence table:

| Method | What it covers | Bound it leaves |
|---|---|---|
| TLC BFS | every reachable state of one finite model | constants, constraints, symmetry |
| TLC simulation | sampled behaviors | coverage (unknown) |
| Apalache | symbolic, bounded | behavior length, data types |
| TLAPS | unbounded proof of what is stated | none in the claim, but high effort and the spec may still be wrong |
| Trace validation | observed runs conform to the spec | only the runs and logged variables observed |

A TLAPS proof by induction has the shape of 12-05: a base case, an induction step, and a back-end decision procedure for temporal logic (`PTL`) that combines them. Accepted in full, it covers every behavior and every value of the constants that the module's `ASSUME` allows, provided no step is omitted and the provers are sound. Apalache needs `@type` annotations. In a bounded run it checks behaviors up to a length; in a one-step induction check (`--init=IndInv --length=1`) the result does not depend on length, only on the constants it was given. The table's Apalache row describes the bounded run. Both tools are optional in this course; their inputs are committed and their output is never shown.

A proof covers exactly its theorem. `Spec => []TypeOK` for the hour clock would still be true of a clock that never moves, so a perfect proof of a weak theorem says nothing about the requirement you did not state.

**A worked example.** A review packet for a lease protocol: TLC exhaustively for two clients and three leases; simulation for ten clients, with its coverage line; an induction check of the one invariant everything depends on; and a note that no proof was attempted.

**Real mistakes.**

- *Reading a missing tool as a broken proof.* `HourClockProof.cfg` reports "cannot find module TLAPS (only this folder and the standard modules are searched)". The proof was not checked at all.
- *Treating a bounded run as unbounded.* A depth-limited check covers behaviors up to its bound and nothing longer, as 12-06-ex2 shows.

**Read more.** [TLAPS documentation](https://tla.msr-inria.inria.fr/tlaps/content/Home.html); [Apalache documentation](https://apalache-mc.org/); the TLA+ tools in the [tlaplus repository](https://github.com/tlaplus/tlaplus). An hour clock is the first example in *Specifying Systems*, and the module's name follows it; this clock's variables, its proof and its cfgs are the course's own.
