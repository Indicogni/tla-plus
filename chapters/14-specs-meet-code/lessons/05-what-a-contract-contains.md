---
id: 14-05
title: What a contract contains
minutes: 43
track: essentials
lab: none
recall: [14-04-a, 13-04-b, 09-01-a]
skills: [acceptance, intent]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 14-04 on fields a TraceSpec ignores, one from chapter 13 on leases without wall clocks, and one from chapter 09 on what makes a property a safety property. Today's spec is a lease, its properties are safety properties, and the question is who gets to change them.

On the essentials track? This lesson and 14-06 build on 14-01 to 14-04: a TraceSpec replays a log, matchers compare fields, and `./tla validate` reports the first divergence. Read their recaps in this chapter's `CONCEPTS.md` first.

The chapter 13 card said to count down rather than keep a growing `now`. `LeaseKV` keeps a growing `now` anyway, for a reason that belongs to this chapter: the servers log absolute ticks, `"t": 5`, and a spec clock that counts the same way lets every matcher compare `Entry.t` with `now` directly. A countdown spec would need the TraceSpec to keep a clock of its own and map the logged ticks onto it. `MaxTime` stops the spec's clock, so the model stays finite; a run that outlasted it would need a bigger bound.

## COMMIT

Lessons 14-05 and 14-06 use a new service: one register guarded by a time-limited lease. Its contract is three files in `specs/`:

- `LeaseKV.tla`, the spec: acquire, renew, write, release, and a clock that ticks.
- `LeaseKVProps.tla`, the properties: what the owner requires, stated over the spec's variables.
- `CONTRACT.md`, the prose: scope, interface, logging plan, acceptance, and who may change what.

`LeaseKVProps.tla` is the finished contract, and two of its properties are this lesson's exercises. Do the exercises before you open it.

A contributor sends a small change to `LeaseKV.tla`. `Renew(c)` used to need `Valid(c)`: `c` holds the lease and it has not run out. Now it needs only `holder = c`, "so that a client that renews a little late is not punished". They do not touch `LeaseKVProps.tla`. CI runs the owner's three properties on the changed spec (`specs/MCLeaseKVLateRenew.cfg`).

```commit
id: a
kind: choice
prompt: The owner's properties run, unchanged, on the contributor's spec. What does TLC report?
choice: x | No violation: the spec defines what is allowed, and it changed consistently. | misc=spec-is-negotiable
choice: y | NoRenewAfterExpiry is violated. | correct
choice: z | LeaseNeverTooLong is violated: a late renewal makes the lease too long. | misc=guard-as-effect
feedback: x | The spec defines what the system may do. The properties define what the owner requires of it, and they are written so that they do not move when the spec does. That separation is the reason for having two files.
feedback: z | Look at the renewal's effect: expires' = now + Dur, exactly as before. The new lease is no longer than any other. What changed is the state the renewal is allowed in, not what it does.
```

In an earlier draft, the owner had written the renewal rule over the action instead of over the variables (`specs/MCLeaseKVLateRenew.tla`):

```tla src=chapters/14-specs-meet-code/specs/MCLeaseKVLateRenew.tla
DraftRenewOnlyWhenValid ==
    [][\A c \in Clients : Owner!Renew(c) => Owner!Valid(c)]_vars
```

`Owner!Renew` is the contract's `Renew`, from `LeaseKV.tla`. The cfg `specs/MCLeaseKVLateRenew.draft.cfg` checks this draft alone on the contributor's spec.

```commit
id: b
kind: choice
prompt: The draft property runs on the contributor's spec, which lets a client renew after its lease ran out. What does TLC report?
choice: x | The draft property is violated, at the late renewal. | misc=property-restates-action
choice: y | No violation. | correct
choice: z | An error: a property cannot name an action. | misc=confuses-error-violation
feedback: x | The draft names the contract's Renew, which already contains Valid(c). "A Renew step happens only when Valid(c)" is then true of every step by definition, including the contributor's late renewals, which are not contract Renew steps at all.
feedback: z | TLC accepts any action inside [][...]_vars. The draft parses and runs. The trouble is what it says, not whether it can be said.
```

## LAB

```sh
./tla check chapters/14-specs-meet-code/specs/MCLeaseKVLateRenew.cfg
./tla check chapters/14-specs-meet-code/specs/MCLeaseKVLateRenew.draft.cfg
```

:::expected 14-specs-meet-code/specs/MCLeaseKVLateRenew

:::reveal a
`NoRenewAfterExpiry` is violated with a trace of {{fact 14-specs-meet-code/specs/MCLeaseKVLateRenew trace_states}} states: a client acquires the lease, three ticks pass, it has run out, and the client renews it anyway. TLC reports the property as `Owner!NoRenewAfterExpiry`, through the instance the wrapper uses.
:::

:::reveal b
No violation, in {{fact 14-specs-meet-code/specs/MCLeaseKVLateRenew.draft distinct}} distinct states, with every action firing and both witnesses reached. Every sign of a healthy check is there, and the property checks nothing. The pass is the bug.
:::

## REASON

If you picked "no violation, the spec changed consistently", you treated the spec as the contract's last word. It is the contract's description of the system, and it is the file most likely to change: someone always has a reason. The properties are the owner's requirements, in a file that changes rarely and only by the owner's hand. A contract has both so that each can check the other.

So what goes in a contract? Three files, each answering one question.

| File | Question it answers | Here |
|---|---|---|
| `Spec.tla` | What may the system do? | `LeaseKV.tla` |
| `Props.tla` | What must always be true of it? | `LeaseKVProps.tla` |
| `CONTRACT.md` | What is in scope, how is it logged, how is it accepted, who changes what? | `CONTRACT.md` |

The course names them `<Module>.tla` and `<Module>Props.tla`, as everywhere else; `Spec.tla` and `Props.tla` are the roles. A fourth piece, the TraceSpec with its cfgs, is the acceptance test, and belongs to the contract too: an implementer who writes their own acceptance test is grading their own homework. Lesson 14-06 shows what that costs.

Read `CONTRACT.md` now. It is short. Notice four things in it.

**The owner owns the spec and the properties.** An implementation's pull request changes implementation files only. Anyone may propose a change to the spec, as the contributor did, and the owner reviews it against the properties. That is what commit a was: the properties caught a spec change that would have weakened the service.

**Properties are stated over variables, not actions.** Here is the shape, in the one property no exercise asks you to write:

```tla src=chapters/14-specs-meet-code/specs/LeaseKVProps.tla
NoWriteWithoutLease == [][val' # val => holder # Nobody /\ now < expires]_vars
```

It never mentions `Write`. It describes a change in the state, the register taking a new value, and what must hold before that change, so it applies to any step that makes the change, whatever the action is called and however it is written. `NoRenewAfterExpiry` works the same way: it names the change a renewal makes to the lease's variables (same holder, same grant, a new expiry) and what must hold in the state before it (the lease has not run out). Writing it is exercise 14-05-ex2. The draft in commit b did the opposite. It named `Renew`, and `Renew` carries its own guard, so the draft said "a step that satisfies the guard satisfies the guard".

:::fold Write something before opening: why did the draft pass even though the contributor's spec renews late? Which steps did it actually constrain?
None. `Owner!Renew(c)` is the contract's renewal, guard included. A late renewal in the contributor's spec is not an `Owner!Renew` step: it fails the guard. So the implication's left side is false for it, and the implication is true. For a step that is an `Owner!Renew` step, `Owner!Valid(c)` is part of the left side. The draft is true of every step of every spec. A property that restates an action checks the action's definition against itself.
:::

:::math src=chapters/14-specs-meet-code/specs/LeaseKVProps.tla
`[][P]_vars`, with `P` an action, is read "always, every step is a `P` step or leaves `vars` unchanged". TLC checks it as an action property: on every step of every behavior. `NoRenewAfterExpiry` and `NoWriteWithoutLease` have that form. `LeaseNeverTooLong` is a state predicate and goes in the cfg as an `INVARIANT`. All three are safety properties: each violation has a finite trace.
:::

**The interface table quotes the formulas, and the formula wins.** `LeaseKV.tla` has comments, and comments drift. `CONTRACT.md` says that where a comment and a formula disagree, the formula is the contract. Keep that sentence in mind for 14-06.

**Acceptance is a procedure, not a feeling.** The properties hold on the spec (`LeaseKVProps.cfg`, with witnesses and full coverage). Every implementation, every seed CI lists, replays as accepted through the owner's TraceSpec, which also checks the properties during the replay. And the last line says what acceptance does not cover.

:::fold Write something before opening: CONTRACT.md ends with a list of what is out of scope. Why write down what the contract does not cover?
Because an acceptance is only as wide as the contract. Clock skew, retries and the network are not in `LeaseKV`, so a replay that passes says nothing about them, and a reader who assumes otherwise is reading coverage into a green line. The list also tells an implementer where a change stops being an implementation detail: a server that starts retrying on its own has changed something the contract never described, and that goes to the owner first.
:::

:::fold Write something before opening: the contract's TraceSpec checks LeaseKVProps during every replay, even though its matchers already use LeaseKV's actions. Why check both?
Because each can be wrong. A matcher can be written loosely, as a teammate or an agent might. Then the property is the net under it: a replay that the loose matcher accepts still violates `NoRenewAfterExpiry` at the step where the code renewed late. Exercise 14-06-ex2 is exactly that. The net has holes of its own. `NoWriteWithoutLease` looks only at steps that change `val`, so a write after the lease ran out that stores the value already in the register changes nothing and passes it; only `MatchWrite`, which uses `Write`'s guard, rejects that record.
:::

:::did-not-show
TLC checked the owner's properties on two models of the lease: the contributor's spec, with two clients, `Dur = 3` and `MaxTime = 5`, and the contract spec in `LeaseKVProps.cfg`. It checked no code. It did not check that the properties are the right requirements, that `CONTRACT.md` matches the modules, or anything about time beyond a counter that stops at `MaxTime`.
:::

:::doesnt-buy
A contract buys a fixed point that implementations, human or agent, can be measured against, and a way to tell a spec change from an implementation change. It does not make the properties right. A property true by definition, like the draft, passes every check with full coverage and witnesses reached. Write each property, then break the spec on purpose and watch the property fail.
:::

## IN YOUR EDITOR

The contract is in `chapters/14-specs-meet-code/specs/`: `LeaseKV.tla`, `LeaseKVProps.tla`, `CONTRACT.md`. Check this lesson's exercises and specs with:

```sh
./tla check 14-05
```

The contract check on the spec itself:

{{output 14-specs-meet-code/specs/LeaseKVProps}}

When you write a property, test it on a spec that is wrong in the way the property should catch. The exercises give you one per property: `LeaseKVLong`, which stacks renewals, and `LeaseKVLateRenew`, the contributor's change.

## PRACTICE

**Warm-up.** `LeaseNeverTooLong`: a lease never reaches more than `Dur` ticks into the future. The course checks it on a spec that stacks renewals.

**Core.** `NoRenewAfterExpiry`, stated over the variables, and named in the contract's cfg. The course checks it on the contributor's late-renewal spec.

**Stretch.** A token-bucket rate limiter, from a skeleton: the property, the TraceSpec and the cfgs that check them.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 14-05, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "14-05 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 14-05-a
q: Name the three files of a contract in this course, and who owns the first two.
a: The spec (what the system may do), the properties (what must always hold, over the spec's variables), and CONTRACT.md (scope, logging plan, acceptance, owners). The owner of the service owns the spec and the properties; implementers change implementation files only.
```

```card
id: 14-05-b
q: Why is a property like [][\A c \in Clients : Renew(c) => Valid(c)]_vars useless when Renew already requires Valid(c)?
a: It is true by Renew's own definition, so it constrains no step. State the requirement over the variables, the change a renewal makes, so that it applies whatever the actions say.
```
