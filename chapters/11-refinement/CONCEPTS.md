<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 11 · Refinement is implication

A recap of each lesson in plain words, for when you come back later. It is not a replacement for the lessons: they have the predictions, the runs and the derivations. The messages quoted here are the real ones, from the course's generated output on the pinned tools.

## 11-01 · One system, three granularities

**The idea.** A model answers only questions that are sentences about its own variables. `AtomicKV` has a store and nothing else, so it can say how the store changes and nothing about clients, backups or acks. `TwoCopyKV` adds a backup. `ReplicatedKV` adds messages and a client who waits for an ack. Each finer model can state more questions, and each usually costs more states: a variable that takes values independently of the others multiplies the number of combinations TLC may reach.

So granularity is a choice you make per question. Start from the sentence you want answered, list the variables it mentions, and model those plus whatever the actions need to change them. If two questions need very different granularities, write two models. The rest of the chapter shows how to check that the finer one keeps the coarser one's promises.

A distinct count measures states, not behaviors. Adding a crash to `TwoCopyKV` adds no state at all: an empty backup next to any primary is already reachable by writing and never copying. The crash only adds new routes to old states. In `ReplicatedKV` the same kind of crash does add states, such as an ack in flight to the client while the backup is empty.

**A worked example (not from the exercises).** A thermostat question: "does the heater ever run with the window open?" needs a variable for the window. "Does the room stay between 18 and 22 degrees?" needs temperature, and no window. Two questions, two models, and neither is wrong.

**Real mistakes.**

- *Expecting a coarse model to answer a fine question.* `AtomicKV` cannot be wrong about the backup; it has none. A pass there is silence, not evidence.
- *Leaving a claim as a placeholder.* TLC warns: "The invariant AckMeansCopied is a constant-level formula (i.e., it contains no variables, primes, or temporal operators) and evaluates to TRUE."
- *Reading a distinct count as "how much the system can do".* It is how many different snapshots it can be in.

**Read more.** Lamport's [*Specifying Systems*](https://lamport.azurewebsites.net/tla/book.html), chapter 14, explains what TLC counts.

## 11-02 · The one-line intent

**The idea.** An *intent spec* states what any correct design must do and nothing about how. For the store it is one action: a write replaces one key's value, all at once. It has only the variables its sentence mentions. A design is then checked against it with a mapping: `KV == INSTANCE AtomicKV WITH store <- primary` substitutes the expression `primary` for `store` everywhere in `AtomicKV`. `KV!Spec` is a formula about the design's variables, and refinement is the claim `Spec => KV!Spec`.

TLC checks it by exploring the design and checking `KV!Spec` as a property. The course splits it into `KVInit == KV!Init` and `KVStep == [][KV!Next]_KV!vars`, so that a failure names its half. Only steps that change the *shadow*, the abstract state read off through the mapping, have to be abstract actions; every other step is a stuttering step, which `[Next]_vars` allows.

A refinement check needs a witness on the shadow, such as `ShadowFull == KV!AllWritten`. If the shadow never moved, every step would be a stutter and the check would pass while meaning nothing.

**A worked example.** A ticket counter whose intent is `n' = n + 1`. A design that hands out tickets from two pre-allocated blocks implements it if the shadow, "the number of tickets handed out", goes up by one per ticket, whatever the blocks do.

**Real mistakes.**

- *Copying the design into the intent.* An intent with `primary` and `backup` admits only designs with exactly those.
- *Following TLC's generic advice.* TLC warns: "The formula KVInit is a state-level formula, but it was used as a PROPERTY (or PROPERTIES), where a temporal formula is typically expected." Checking it as an invariant instead fails on the first write, because `Init` describes the first state only.

**Read more.** *Specifying Systems*, chapter 5, which states as a theorem that a write-through cache implements a memory specification, and explains the refinement mapping a proof of it would need; free from the page linked under 11-01. Read it after your attempt at gate 11, which it would otherwise spoil.

## 11-03 · Refinement mappings

**The idea.** A mapping gives each abstract variable an *expression* over the implementation's variables, not a variable with the same name. The alternating bit protocol has no queue, but its state determines which message a perfect channel would be holding: the current message while the sender waits and the receiver has not yet delivered it, otherwise nothing. Written as `Pending`, that expression makes every resend, loss and stale ack a stutter of `ReliableChannel`.

To find a mapping, tabulate: one row per kind of implementation state, one column per abstract variable, the abstract value in each cell. Then write the rows as one `IF` or `CASE`. If two rows look the same in the implementation's variables but need different abstract values, no expression exists, which is lesson 11-05.

Same-named variables are substituted by `INSTANCE` automatically, and that default is a mapping too. It says "the implementation's `out` means what the intent's `out` means", and nobody checks the meaning. A relay that calls its forwarding log `out` passes a check that never looks at the receiver.

The abstract spec has no state of its own in the check, so TLC reports exactly as many distinct states as for the implementation alone. Checking a refinement costs work per step, not more states.

**A worked example (not from the exercises).** A cinema's intent has one variable, `booked`, the set of booked seats, and one action: a free seat joins the set. The implementation keeps two flags per seat. A seat is first `held[s]` while the customer pays, then `taken[s]` when the payment clears, and a hold can also be abandoned. The mapping is `booked <- {s \in Seats : taken[s]}`. A hold changes no `taken` flag, so it is a stutter; so is an abandoned hold; a cleared payment sets one flag, which is one abstract booking. Mapping `booked` to the held seats instead fails as soon as a seat leaves the held set, whether its payment clears or its hold is abandoned: the intent has no step that un-books a seat.

**Real mistakes.**

- *Mapping to the wrong variable.* "The messages in the data channel" counts copies of packets, not messages. TLC: `action property ChanStep violated; trace has 2 states (1 steps)`.
- *Trusting the default.* The relay's log passes as `out`; the mapping the intent means, `out <- got`, fails: `action property GotStep violated; trace has 7 states (6 steps)`.
- *Getting the order wrong.* In a computed queue, the head must be the message nearest delivery.
- *Getting the domain wrong.* Reading the whole store off one shard fails before any step: `property KV!Init violated; an initial state violates it`.

**Read more.** Martín Abadi and Leslie Lamport, ["The Existence of Refinement Mappings"](https://lamport.azurewebsites.net/pubs/abadi-existence.pdf), *Theoretical Computer Science* 82(2), 1991. The alternating bit protocol is from K. A. Bartlett, R. A. Scantlebury and P. T. Wilkinson, "A note on reliable full-duplex transmission over half-duplex links", *Communications of the ACM* 12(5), 1969 (cited in chapter 08). Lamport's [TLA+ Video Course](https://lamport.azurewebsites.net/video/videos.html) also teaches refinement with this protocol, in its lectures on the alternating bit protocol and on refinement mappings.

## 11-04 · Break the mapping, read the trace

**The idea.** TLC prints a refinement counterexample as a trace of the implementation only. To read it, compute the shadow in each state, by hand from `./tla trace --full`; the violating step is the first pair of shadows that is neither an abstract step nor a stutter. The check judges shadows, never mechanisms: a sync that copies a whole map is one abstract write if only one key differs.

Refinement works at all because every TLA formula is *stuttering invariant*. TLA has no next-state operator: an action can appear only as `[A]_v` or `<<A>>_v` (inside `[]`, `<>`, `WF` and `SF`), and the hiding operator `\EE` is defined so that it keeps the property. Neither form can tell a step that leaves `v` unchanged from no step at all. So an implementation's internal steps become abstract stutters. A mapping that forces an abstract variable to change on every implementation step, such as a clock that swings on every step, takes those stutters away. `ClockedKV`'s `Write` must change the key's value, so under such a clock every implementation step would have to be a real write, and no finer-grained design can pass.

When a check fails, decide which side is wrong before changing anything: the design, the mapping or the intent. The failing step tells you where to look, not who is to blame.

**A worked example (not from the exercises).** An order-tracking intent with a counter `events` that goes up by one each time an order changes status. The implementation is a service that also polls a database. Mapping `events` to the service's request counter fails on the first poll: the counter moves, and the intent has no step that moves `events` without a status change. The intent may count its own steps. The mapping must make that count move only on steps the intent can explain: here, a counter of status changes, which stutters during polls.

**Real mistakes.**

- *Picking the shadow by intuition.* The backup "survives", but it can crash empty: `action property KVStep violated; trace has 5 states (4 steps)`.
- *Step-locking the mapping.* `action property CKStep violated; trace has 2 states (1 steps)`: the first put swings the clock and writes nothing.
- *Blaming the design first.* A failure can be the design, the mapping or the intent. Decide which before changing anything.

**Read more.** Leslie Lamport, ["The Temporal Logic of Actions"](https://lamport.azurewebsites.net/pubs/lamport-actions.pdf), *ACM TOPLAS* 16(3), 1994, on stuttering invariance and implementation as implication.

## 11-05 · When no mapping exists

**The idea.** Sometimes no expression works, because two implementation states that are equal now need different abstract values: the implementation discarded information the abstract spec keeps. `LazyKV` keeps only current values; `LooseKV`'s `seen` keeps every value ever written. The fix is an *auxiliary variable*. A *history variable* records the past. It must not change behavior: no guard reads it, no other update depends on it, and every original step, and every original initial state, can still happen with some value for it. Then the intent with `seen` hidden, `\EE seen : LooseKV!Spec`, is implied, and adding the history variable is how you show TLC one way to fill in `seen`. An implementation's internal variables need no mapping, because the mapping supplies only the abstract spec's variables; hiding them, as in `\EE net, busy, backup : Spec`, changes nothing about a check whose abstract side never mentions them.

When the abstract spec decides something earlier than the implementation, the past is not enough and you need a *prophecy variable*; this course names it and does not exercise it.

Fairness does not come along with refinement. A spec with no fairness allows stopping, so it cannot imply any liveness property that a behavior stuck in its initial state violates. Check `Chan!Liveness` through the mapping on a spec that includes the implementation's own fairness, and expect to think about which kind: on a lossy channel a receive is enabled only now and then, so weak fairness on the receiver is not enough.

**A worked example (not from the exercises).** An audit log promise, "every approved request appears in the log", over a system that deletes requests after approval. Two runs, one that approved and deleted request `r` and one that never saw it, can end in the same state, so no mapping can tell the log which requests to show. A history variable of approved requests, added by the approve step and read by nothing, supplies it.

**Real mistakes.**

- *Looking for a cleverer mapping.* `action property LooseStep violated; trace has 3 states (2 steps)`: two writes, and the first value is gone from every variable.
- *Assuming fairness carries over.* `temporal property ChanLiveness violated; trace of 2 states, then stuttering forever`, with TLC's own warning that the counterexample "may be caused by the absence of a fairness constraint".
- *A history variable that steers.* If any guard reads it, the pass is about a different system.

**Read more.** Leslie Lamport and Stephan Merz, ["Auxiliary Variables in TLA+"](https://arxiv.org/abs/1703.05121), 2017, and Abadi and Lamport, cited under 11-03.
