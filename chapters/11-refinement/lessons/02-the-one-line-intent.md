---
id: 11-02
title: The one-line intent
minutes: 44
track: core
lab: none
recall: [11-01-a, 04-02-a, 09-03-a]
skills: [abstraction, intent]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 11-01 on what a coarse model can answer, one from chapter 04 on what a stuttering step leaves unchanged, and one from chapter 09 on what `PROPERTY` does with a formula that has no `[]`. The last two do the heavy lifting today.

## COMMIT

The intent of the store is `AtomicKV`, one action long. To check that `ReplicatedKV` keeps it, `specs/MCReplicatedKV.tla` reads the abstract store off the primary:

```tla
KV == INSTANCE AtomicKV WITH store <- primary
```

`INSTANCE ... WITH` is read "the module AtomicKV, with primary put in place of store". Its cfg checks `KV!Spec`, AtomicKV's whole behavior spec seen through that substitution, against every behavior of `ReplicatedKV`.

```commit
id: a
kind: choice
prompt: ReplicatedKV's ClientPut step changes net and busy but not primary. AtomicKV has no action for sending a message. What does TLC make of that step?
choice: x | A violation: no action of AtomicKV explains it. | misc=step-needs-matching-action
choice: y | Nothing wrong: seen through the mapping, it is a step that leaves store unchanged. | correct
choice: z | An error: ReplicatedKV has variables that AtomicKV never declares. | misc=refinement-is-renaming
feedback: x | Only a step that changes the shadow needs an AtomicKV action to explain it. A step that leaves primary alone leaves the abstract store alone, and AtomicKV's Spec allows such steps: that is what the subscript in [][Next]_vars says.
feedback: z | The mapping must supply AtomicKV's variables, nothing more. ReplicatedKV may have as many other variables as it likes; AtomicKV does not mention them, so it says nothing about them.
```

```commit
id: b
kind: choice
prompt: You are writing the intent spec of the store, the one every design is checked against. Which variables should it have?
choice: x | store, primary and backup, so it matches the real system. | misc=intent-copies-implementation
choice: y | store only. | correct
choice: z | store and busy, so it can say when the client is waiting. | misc=intent-copies-implementation
feedback: x | Then only a design with exactly a primary and a backup could satisfy it. A store with three replicas, or none, would fail the intent for reasons that have nothing to do with being a store.
feedback: z | Whether the client waits, and how, is a design choice. The intent says what a write does to the store. A spec about the client's waiting would be a second, different intent.
```

## LAB

```sh
./tla check chapters/11-refinement/specs/MCReplicatedKV.cfg
```

:::expected 11-refinement/specs/MCReplicatedKV

:::reveal a
No violation of `KVInit` or `KVStep` in {{fact 11-refinement/specs/MCReplicatedKV distinct}} distinct states, every action fired, and the witness `ShadowFull` was reached. `ClientPut` is one of the steps that leave the shadow unchanged, and AtomicKV allows those.
:::

:::reveal b
`store` only. An intent spec states what any correct design must do and nothing about how. The primary, the backup and the client's waiting are how; they belong in the design, which is checked against the intent.

You can watch choice x fail a good design. `specs/TwoCopyIntent.tla` is the intent with a backup added, in which every write reaches the store and the backup in the same step, and `specs/MCTwoCopyIntent.cfg` checks `ReplicatedKV` against it:

```sh
./tla check chapters/11-refinement/specs/MCTwoCopyIntent.cfg
```

`TCStep` is violated after a trace of {{fact 11-refinement/specs/MCTwoCopyIntent trace_states}} states: the primary applies a put while the backup is still behind. That is the same design that passes against `AtomicKV`. Nothing is wrong with it; the intent made a design decision for it.
:::

## REASON

If you picked "a violation", you expected every step of `ReplicatedKV` to be one of AtomicKV's steps. Only the steps that change the shadow have to be. Here is the whole intent again:

```tla
Write(k, v) ==
    /\ store' = [store EXCEPT ![k] = v]
```

One key changes, to a value a client may write, in one step. It says nothing about servers, messages, clients or time, and that silence is the point. Every one of those details is a decision a design makes, and the intent must not make it for them.

Now the check. `INSTANCE AtomicKV WITH store <- primary` substitutes the expression `primary` for the variable `store` everywhere in AtomicKV. So `KV!Spec` is a formula about ReplicatedKV's variables: "`primary` starts as `Empty`, the map that sends every key to `NoVal`, and every step either writes one key of `primary` or leaves `primary` unchanged." Call `primary`, viewed this way, the *shadow*: the abstract state the mapping reads off each concrete state. Refinement is the claim that every behavior of the design, viewed through the mapping, is a behavior of the intent.

:::math src=chapters/11-refinement/specs/MCReplicatedKV.tla
Refinement is implication. `ReplicatedKV` implements `AtomicKV` under the mapping exactly when `Spec => KV!Spec` holds of every behavior, where `KV!Spec` is AtomicKV's `Spec` with `primary` substituted for `store`. TLC checks the implication by exploring `Spec` and checking `KV!Spec` as a property.
:::

`KV!Spec` is `KV!Init /\ [][KV!Next]_KV!vars`. The cfg checks the two halves under their own names, `KVInit` and `KVStep`, so that when one fails, TLC's report says which. `KVStep` is the subscripted box from chapter 04: every step is an `AtomicKV` step *or* leaves `KV!vars`, which is `<< primary >>`, unchanged. `ClientPut`, `BackupApply`, `ClientAck` and `BackupCrash` do not touch `primary`, so they pass as stuttering steps of the abstract store. Only `PrimaryApply` moves the shadow, and it moves it by exactly one write.

:::fold Write something before opening: the cfg also names a witness, ShadowFull, on the shadow. What failure is that witness for?
For a refinement that passes because the shadow never moves. If the mapping read the store off something constant, every step would be a stuttering step, `KVStep` would hold in every behavior, and the check would mean nothing. `ShadowFull == KV!AllWritten` must be reached, which forces the shadow to take real writes. A witness on the implementation, such as "the backup fills up", would not catch it: the protocol can do all its work while a bad mapping looks away.
:::

:::lying
Read the full output. TLC warns that `KVInit` is a state-level formula used as a `PROPERTY`, that it is checked only in the initial state, and that you should use `INVARIANT KVInit` if you want it to hold in all states. Predict what happens if you take that advice. `specs/MCReplicatedKV.initinv.cfg` does exactly that.
:::

:::fold Write something before opening: what does TLC report for MCReplicatedKV.initinv.cfg, and why is the warning not a bug in the check?
`KVInit` is violated after a trace of {{fact 11-refinement/specs/MCReplicatedKV.initinv trace_states}} states: the first write reaches the primary, and the shadow no longer sends every key to `NoVal`. Of course it is not; `AtomicKV`'s `Init` describes the first state of a behavior, not every state. Checking it only in the initial state is exactly right here. TLC's warning is generic advice for the common mistake from chapter 09, a `PROPERTY` that was meant to be an invariant. It does not know which one you meant.
:::

:::tlc src=chapters/11-refinement/specs/MCReplicatedKV.cfg
TLC checks a refinement as a `PROPERTY`, never as an `INVARIANT`: `[][KV!Next]_KV!vars` is a claim about steps, not about one state. A `PROPERTY` that is a state predicate, such as `KVInit`, is checked in the initial states only, and TLC warns about it every time.
:::

Notice what the passing check does not say. It does not say that a client reading the store sees the latest value: `AtomicKV` has no reads. It does not say the backup is useful: the intent never mentions it. A refinement is exactly as strong as the intent, and the intent is exactly as strong as the sentence you wrote. That is why writing the one line is the hard part.

An intent can also be too strong. Suppose a teammate adds a second rule to `AtomicKV`: "a key, once written, is never written again". It sounds like extra safety. Under that intent `ReplicatedKV` fails: nothing stops a client from putting `v2` to a key that holds `v1`, and when the primary applies it, the shadow takes a step the intent forbids. So would any design of this product, because the rule forbids the overwrite the store exists to do. A too-strong intent fails good designs. A too-weak one passes bad ones. Both look fine on the page.

:::fold Write something before opening: how would you tell, before writing any design, whether an intent is too weak or too strong?
Write down two behaviors you know are wrong, such as a write that changes two keys, and two you know are right, such as overwriting a value. Check that the intent rules out the first pair and allows the second. In this course that test is a grader cfg or a mutant; on a whiteboard it is a list. The Core exercise below does exactly this for a lock, with one check from each side.
:::

:::did-not-show
The check covered two keys and two values, one client, a primary that never fails, and a network that never loses a message. It showed that the primary's map changes one key at a time and never takes a written key back to `NoVal`. A key going back to an older value is not ruled out: under this intent it looks like a new write. It said nothing about reads, about the backup being up to date, or about the client's ack, because `AtomicKV` mentions none of them.
:::

## IN YOUR EDITOR

The intent is `chapters/11-refinement/specs/AtomicKV.tla` and the check is `MCReplicatedKV.tla` next to it. Check this lesson's exercises with:

```sh
./tla check 11-02
```

When you write an intent spec for your own system, write the sentence first: "a write replaces one key's value, all at once". Then give the spec only the variables that sentence mentions. If you find yourself adding a variable because the design has it, stop and ask whether a different correct design would need it too. If not, it belongs in the design.

Then run the refinement check early, before the design is finished. A failing refinement on a half-built design is cheap to read: few actions, short traces.

## PRACTICE

**Warm-up.** Product adds delete. Add it to the intent, and see whether `ReplicatedKV`, which never deletes, still implements the new intent.

**Core.** Write the one-line intent of a lock, and check it from both sides: a message-based lock server must implement it, and it must not let the lock pass between clients without being free.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 11-02, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "11-02 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 11-02-a
q: In a refinement check, which implementation steps must match an action of the abstract spec?
a: Only the steps that change the shadow, the abstract state read off through the mapping. Every other step is a stuttering step of the abstract spec, which [Next]_vars allows.
```

```card
id: 11-02-b
q: Why does a refinement check need a witness on the shadow, not only on the implementation?
a: A mapping that never moves makes every step a stuttering step, so the refinement holds while saying nothing. A witness on the shadow shows that the mapped state really changes; the implementation can do all its work while a bad mapping looks away.
```
