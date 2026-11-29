---
id: 11-04
title: Break the mapping, read the trace
minutes: 44
track: core
lab: filmstrip
lab_model: 11-refinement/specs/BackupShadowKV.film
recall: [11-03-a, 04-04-a, 04-03-a]
skills: [abstraction, counterexamples]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 11-03 on mappings as expressions, and two from chapter 04: what stuttering invariance is, and why SANY rejects `[]Next`. Chapter 04 promised that the box's odd subscript would pay for itself. This is the lesson where it does.

## COMMIT

A teammate argues that the backup is "the real store", because it is the copy that survives a primary failure. `specs/BackupShadowKV.tla` is 11-02's refinement check with one line changed:

```tla
KV == INSTANCE AtomicKV WITH store <- backup     \* <- the only change
```

```commit
id: a
kind: choice
prompt: TLC checks KVStep with the abstract store read off the backup. Where does the first violation happen, if anywhere?
choice: x | At the backup's first sync: it installs the primary's whole map, not one key. | misc=judges-step-by-code
choice: y | At a crash of the backup. | correct
choice: z | Nowhere: the backup holds only values the client wrote. | misc=refinement-checks-values
choice: w | At the client's first put, which leaves the shadow where it was. | misc=step-needs-matching-action
feedback: x | TLC never looks at what the code did. It compares the shadow before and after the step. After one put, how many keys does the sync change in the backup's map?
feedback: z | AtomicKV promises more than "only written values". It says how the store may change in one step, and one kind of change is missing from its only action.
feedback: w | A step that leaves the shadow alone is a stuttering step of AtomicKV, and [Next]_vars allows it. That was 11-02.
```

Now a different teammate, who likes clocks. `specs/ClockedKV.tla` is `AtomicKV` with a variable `beat` that swings between "tick" and "tock" on every write. `specs/LockstepKV.tla` gives `ReplicatedKV` a matching `clock` that swings on every step of the protocol, and maps `beat <- clock`, `store <- primary`.

```commit
id: b
kind: choice
prompt: LockstepKV keeps 11-02's passing mapping for store and adds a clock that swings on every protocol step. What does TLC report for CKStep?
choice: x | No violation: 11-02 already showed that store <- primary works. | misc=stutter-is-optional
choice: y | A violation at the first PrimaryApply, when the shadow store changes. | misc=step-needs-matching-action
choice: z | A violation on the very first step. | correct
feedback: x | The store part still works. But the shadow is now a pair, store and beat, and a step is a stutter only if neither part changes.
feedback: y | Look earlier. The client's put leaves the store alone and swings the clock. What does ClockedKV allow a step that moves beat to do with store?
```

## LAB

Run both checks, the clock first:

```sh
./tla check chapters/11-refinement/specs/LockstepKV.cfg
./tla check chapters/11-refinement/specs/BackupShadowKV.cfg
./tla trace --full
```

The last command prints every variable of the most recent trace, the backup check's. Keep it open: in REASON you write the shadow next to it by hand.

:::expected 11-refinement/specs/BackupShadowKV

:::reveal a
`KVStep` is violated after a trace of {{fact 11-refinement/specs/BackupShadowKV trace_states}} states. The sync passes; the crash does not. A crash empties the backup's map, and no `AtomicKV` step ever takes a key back to `NoVal`.
:::

:::reveal b
`CKStep` is violated after a trace of {{fact 11-refinement/specs/LockstepKV trace_states}} states: the initial state and the client's first put. The put swings the clock, so the shadow is not stuttering, and it leaves `primary` alone, so the shadow is not a write.
:::

## REASON

If you picked "at the first sync", you judged the step by what the code did: the backup threw away its map and installed a new one. A refinement check never asks what the code did. It asks one question per step: read the shadow off the state before and the state after, and is that pair a step of the abstract spec? Work it state by state, on paper, from the `./tla trace --full` output.

:::fold Write something before opening: write the shadow, the backup's map, next to each state of the trace. Which step is the first one AtomicKV cannot explain?
The put leaves the backup alone: stutter. The primary applies the put, and the backup is still alone: stutter. The sync installs a map that differs from the backup's in one key, which became a written value: that is `Write(k, v)`. The crash takes the shadow from one written key back to `Empty`, every key at `NoVal`. `AtomicKV`'s only action sets a key to a value in `Vals`, and `NoVal` is not in `Vals`. Nothing explains it.
:::

Now check your column against the lab:

:::lab filmstrip model=11-refinement/specs/BackupShadowKV.film caption="What you're looking at: the backup check's counterexample, one frame per state, with the shadow under each frame. Compare it with the column you wrote, then find the first frame whose shadow AtomicKV cannot reach."
:::

:::lying
The sync copies the primary's entire map, every key, in one step. TLC accepted that step as a single one-key write without a murmur. Is TLC being sloppy about what "one key" means? Predict before you open the next fold.
:::

:::fold Write something before opening: why does TLC accept a whole-map copy as a one-key write?
Because, seen through the mapping, it is one. Before the sync the backup was empty; after it, one key holds a value and the other still holds `NoVal`. The pair of shadows is exactly a `Write`. Copy a map that differs in two keys and the same code would fail. The check judges shadows, not mechanisms: an intent cannot know how a design does its work.
:::

So the backup is the wrong variable, and the trace says why in one step: the backup can lose a written key, and the intent never takes a written key back to `NoVal`. You found that without reading the protocol: one abstract value per state, then the first jump the abstract spec forbids. That is how every refinement counterexample is read.

:::fold Write something before opening: so store <- primary is right. Would it still be right in a store where the primary can fail too?
Only if a failure never loses what the primary held. When a primary fails and a backup takes over, the store a client sees is the new primary's map, so the shadow jumps from one map to another in one step. That jump is an `AtomicKV` step only if the two maps agree, or differ in one key by a value someone wrote. The mapping stays the same; the design has to earn it. The chapter review is a teammate's failover that does not.
:::

Now the clock. Its failure is stranger: each half of the mapping is fine on its own, and together they fail on the first step.

`ReplicatedKV` takes four steps to do one write: put, apply, sync, ack. Exactly one of them, the apply, changes the shadow store. The other three have to be stuttering steps of the intent. `ClockedKV` allows stuttering steps; every TLA spec does, because its `Next` sits inside `[...]_vars`. But the mapping fixes `beat` to a clock that moves on every step, so in the abstract view nothing ever stutters. The put has to be a `ClockedKV` step that swings the beat and leaves the store alone, and since `Write` must change the key's value (`store[k] # v`), there is no such step.

:::fold Write something before opening: could any implementation with more steps per write than ClockedKV refine it under a clock like this one?
No. Under a clock that moves on every implementation step, the abstract spec has to take a step whenever the implementation does, and every `ClockedKV` step that is not a stutter changes the store. Each implementation step must then be a full abstract write. An implementation that does a write in four steps would need four writes. The only implementations that pass are those with exactly the intent's granularity: one step per write, with no internal steps. `ClockedKV.tla`'s module comment says why its `Write` needs the `store[k] # v` guard for this to hold.
:::

:::math src=chapters/11-refinement/specs/LockstepKV.tla
A formula is *stuttering invariant* when adding or removing steps that leave its variables unchanged never changes whether it is true. Every TLA formula is. TLA has no next-state operator: an action can appear only as `[A]_v` or `<<A>>_v` (inside `[]`, `<>`, `WF` and `SF`), and the hiding operator `\EE` of lesson 11-05 is defined so that it keeps the property. Neither form can tell a step that leaves `v` unchanged from no step at all. That is what lets refinement be plain implication: the implementation's internal steps become abstract stutters. A mapping that forces an abstract variable to change on every implementation step takes those stutters away.
:::

The clock was never the problem. Making it move on every step was: the Warm-up keeps `ClockedKV` and `beat <- clock`, and passes once the clock swings only on writes. The same mistake can look like mapping an abstract counter, round or event log to an implementation variable that also changes on internal steps. The intent may count its own steps. The mapping must make that count move only on steps the intent can explain, and stutter the rest of the time.

:::tlc src=chapters/11-refinement/specs/BackupShadowKV.cfg
A refinement failure is an action property violation: TLC names `KVStep` and prints a trace of the implementation only. To read it, compute the shadow per state, by hand or with an `ALIAS` that adds it to every state, as `BackupShadowKV.film.cfg` does for the lab.
:::

:::did-not-show
Both checks stop at the first bad step, so neither says how many other steps are bad. The backup check used two keys and two values; the crash would break it with any number. Neither check says that the primary is the right shadow in a system where the primary can fail too: that needs a model with failover, which the chapter review supplies.
:::

## IN YOUR EDITOR

The two broken checks, and the clock module, are in `chapters/11-refinement/specs/`. Check this lesson's exercises with:

```sh
./tla check 11-04
```

The clock failure, on the first step:

{{output 11-refinement/specs/LockstepKV}}

When your own refinement check fails, resist reading the protocol first. Run `./tla trace --full`, write the shadow next to each state, and find the first pair the abstract spec cannot explain. Then ask which side is wrong: the design, the mapping, or the intent. In this lesson it was the mapping both times. The review in this chapter is a case where it is the design.

## PRACTICE

**Warm-up.** Keep `LockstepKV`'s clock, but let it stutter. Decide on which steps it should swing.

**Core.** A key moves from one shard to another. Write the mapping, the move and a witness, so that a client reading the store sees nothing happen when the key moves.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 11-04, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "11-04 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 11-04-a
q: How do you read a refinement counterexample?
a: Compute the shadow, the abstract state the mapping reads off, in every state of the trace. The violating step is the first pair of shadows that is neither an abstract step nor a stutter. TLC prints only the implementation; the shadow is your job.
```

```card
id: 11-04-b
q: Why can no finer-grained implementation refine an abstract spec under a mapping that changes an abstract variable on every step?
a: Then the abstract spec must take a step whenever the implementation does, so no implementation step can be an abstract stutter. An implementation that needs several steps per abstract step has nowhere to put the extra ones.
```
