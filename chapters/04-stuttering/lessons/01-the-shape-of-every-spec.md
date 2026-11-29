---
id: 04-01
title: The shape of every spec
minutes: 42
track: essentials
lab: none
recall: [03-01-b, 02-03-a, 01-03-a]
skills: [intent, abstraction]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 03-01 (what a cfg tells TLC that the module does not), one from chapter 02 (what `\/` does inside an action), and one from chapter 01 (why a behavior never ends). The last one carries this whole chapter: a clock that stops still has a next state. It is the same state again.

## COMMIT

This chapter's spec is the smallest one in the course. `specs/HourClock.tla` is the hour hand of a clock, and nothing else. One variable, `hr`, from 1 to 12. It starts at 12, and its one action moves it on an hour:

```tla
Advance ==
    /\ hr' = IF hr = 12 THEN 1 ELSE hr + 1
```

The whole system is one line, the shape you met in 03-01:

```tla
Spec == Init /\ [][Next]_vars
```

Here `vars` is `<< hr >>` and `Next` is `Advance`. A behavior is an infinite sequence of states, so write one down as the values of `hr`, in order.

```commit
id: a
kind: choice
prompt: Does Spec allow the behavior 12, 12, 1, 2, 2, 2, 3, 4, ... in which the hand sometimes stays put?
choice: x | Yes. A step that leaves hr where it was is allowed between moves. | correct
choice: y | No. Next says the hand moves, and Spec says every step is a Next step. | misc=box-forces-steps
choice: z | Only in TLA, the logic. TLA+, the language TLC reads, does not allow it. | misc=tla-vs-tlaplus
feedback: y | Read the box again: [Next]_vars, not Next. The subscript adds a second way to take a step. Pull the formula apart below and find it.
feedback: z | TLA+ is TLA plus the mathematics to write states and actions in. It does not change what [][Next]_vars means, and TLC checks the formula as written.
```

A teammate has made a copy, `specs/RestingClock.tla`. It is identical except for one more action in `Next`, "so the clock is allowed to wait between hours":

```tla
Rest ==
    /\ UNCHANGED hr
```

`HourClock` has {{fact 04-stuttering/specs/HourClock distinct}} distinct states, one per hour.

```commit
id: b
kind: number
prompt: How many distinct states will TLC report for RestingClock?
answer: {{fact 04-stuttering/specs/RestingClock distinct}}
band: exact | Right. Rest adds steps, but every one of them lands on the state it started from.
band: close | Close, but a state is only a value for every variable, and Rest adds no new value of hr.
band: low | Under. Rest takes nothing away: every Advance step is still there. | misc=stutter-adds-states
band: high | More than double. A state is the values of the variables, not the path that reached them or the action that produced them. | misc=counts-paths-not-states
band: other | If you said twice as many, you counted a resting hand at 3 as a different state from a moving hand at 3. A state is only the values of the variables, and hr is 3 in both. | misc=stutter-adds-states
```

## LAB

Run the hour clock, then the teammate's copy:

```sh
./tla check chapters/04-stuttering/specs/HourClock.cfg
./tla check chapters/04-stuttering/specs/RestingClock.cfg
```

:::expected 04-stuttering/specs/RestingClock

:::reveal a
Yes. Every step of that behavior is either an `Advance` step or a step where `hr` stays the same, and `[Next]_vars` allows both. The repeated `12` and the repeated `2` are *stuttering steps*: steps that change none of the variables in the subscript. No cfg line was needed to allow them. They are in `Spec` itself.
:::

:::reveal b
{{fact 04-stuttering/specs/RestingClock distinct}} distinct states, the same as `HourClock`. Look at the other number: TLC *generated* {{fact 04-stuttering/specs/RestingClock generated}} states for `RestingClock` and {{fact 04-stuttering/specs/HourClock generated}} for `HourClock`. The extra ones are the `Rest` steps. Each lands on the state it started from, which TLC has already seen.
:::

## REASON

If you said no, you read `[][Next]_vars` as "every step is a `Next` step". Nearly everyone does at first, because the box looks like a loop and `Next` looks like its body. It is neither. It is a formula, and we can take it apart one symbol at a time.

Start with the outside. `Spec` is true or false of a whole behavior. `Init` is a state predicate: TLA reads it as a claim about the first state. `/\` (read "and") joins two claims about the same behavior. That leaves `[][Next]_vars`.

`[]` is read "always". `[]F` says that `F` holds now and at every point from here on. What is `F` here? It is `[Next]_vars`, read "square `Next` sub `vars`". That is an *action*: a claim about a pair of states, the step from one state to the next. It is short for

```text
Next \/ (vars' = vars)
```

"A `Next` step, or a step after which `vars` has the value it had before." `vars'` is read "`vars` prime", the value in the next state. Since `vars` is the tuple `<< hr >>`, the tuple is unchanged exactly when `hr` is. Put back together, `Spec` says: the first state satisfies `Init`, and every step either is a `Next` step or leaves every variable in `vars` alone.

Try it on a behavior that begins `12, 1, 1, 2`. The first state has `hr = 12`, so `Init` holds. The step from `12` to `1` satisfies `Advance`, the first disjunct. The step from `1` to `1` fails `Advance`, which wants `2`, and satisfies the second disjunct. The step from `1` to `2` is an `Advance` again. Every step passes one of the two tests, so far, and the behavior is allowed as long as every later step does the same. Now try `12, 3`. `Advance` wants `1`, and `hr` changed, so neither disjunct holds. One bad step, and the whole behavior is out: `[]` means every step, not most of them.

:::fold Write something before opening: where in the formula is a step from noon to noon allowed?
In the second disjunct of `[Next]_vars`. `vars' = vars` is true of that step, so `[Next]_vars` is true of it, whatever `Next` says. `Advance` itself is false of that step: it demands `hr' = 1`.
:::

Now the teammate's `Rest`. It is `UNCHANGED hr`, which is `hr' = hr`. Every `Rest` step is a step that leaves `vars` alone, and `[Next]_vars` allowed those already. So

```text
[Advance \/ Rest]_vars    and    [Advance]_vars
```

are the same action, and the two specs allow exactly the same behaviors. The teammate added a name, not a behavior. TLC agrees in its own way: same distinct states, more generated ones.

:::math src=chapters/04-stuttering/specs/RestingClock.tla
`[A]_v` is defined as `A \/ (v' = v)`. Adding a disjunct `B` that implies `v' = v` leaves it unchanged: `[A \/ B]_v` equals `[A]_v`. `Rest` is such a `B`.
:::

The subscript also has a mirror image. `<<A>>_v`, read "angle `A` sub `v`", is short for

```text
A /\ (v' # v)
```

"An `A` step that really changes `v`." `#` is read "is not equal to". Where the square form forgives a step that changes nothing, the angle form insists on change. For the teammate's action, `<<Rest>>_vars` is false of every step there is: no step both leaves `hr` alone and changes it. That is the precise way to say "`Rest` never does anything". You will need the angle form in chapter 10, where fairness talks about steps that must eventually happen. A step that changes nothing will not count as one.

:::fold Write something before opening: is `<<Advance>>_vars` true of the step from noon to one o'clock? Of a step that stays at three o'clock?
Of the first, yes: it is an `Advance` step, and `hr` changed. Of the second, no: `Advance` wants `hr' = 4`, and `hr` did not change, so both conjuncts fail. `[Advance]_vars` is true of both steps. The square form lets the repeat through, and the angle form does not.
:::

:::fold Write something before opening: ./tla printed "coverage: all 2 actions fired" for RestingClock. Did Rest do anything?
Nothing visible. `./tla` counts an action as fired when TLC generated at least one state from it, even a state it had already seen. Every `Rest` step leads back to where it started. The coverage line is true, and it does not mean that `Rest` matters.
:::

One more pair of names, because you will meet both, and the third choice in the first prediction mixed them up.

:::math src=chapters/04-stuttering/specs/HourClock.tla
*TLA*, the Temporal Logic of Actions, is the logic: state predicates, actions, `[]`, `[A]_v` and `<<A>>_v`, and what they mean for behaviors. *TLA+* is the language built on it: modules, `EXTENDS`, `CONSTANTS`, `VARIABLES`, definitions with `==`, and ordinary mathematics (numbers, sets, functions, `IF THEN ELSE`) to write the predicates and actions in. Label the parts of `Spec == Init /\ [][Next]_vars` in `HourClock.tla`. TLA: the `/\` that joins two claims about the behavior, the box `[]`, and the square brackets with their subscript. TLA+: the module around them, the `==` that names `Spec`, and the definitions behind `Init`, `Next` and `vars`, down to the `IF THEN ELSE` in `Advance`. TLA+ adds a way to write states and actions down; it adds nothing to what the formula means. SANY parses all of it, and TLC checks the formula as written, stuttering steps included.
:::

:::tlc src=chapters/04-stuttering/specs/HourClock.cfg
`SPECIFICATION Spec` tells TLC to take the first state from `Init` and the steps from the box. TLC builds the state graph from `Next`. For invariants and action properties it never needs the stuttering steps: they lead back to the state they started from, so they can never reach a new state or break an invariant. For liveness, in chapter 09, they matter, and TLC will show you a behavior that stutters for ever.
:::

That is why the stuttering steps went unnoticed for three chapters. They were always in `Spec`. Every check so far was an invariant, and to an invariant a step that goes nowhere new is invisible. Next lesson asks what they leave unchanged, and the answer is less than you think.

:::did-not-show
TLC explored the reachable states of each clock and checked `TypeOK` in every one. It does not list behaviors, so it never showed you the behavior that stutters at `12` for ever, though `Spec` allows it. It says nothing about real time: a step here is one move of the hand, not an hour. And coverage said `Rest` fired without saying that it changed nothing.
:::

## IN YOUR EDITOR

The specs are in `chapters/04-stuttering/specs/`. Check this lesson's exercises with:

```sh
./tla check 04-01
```

The hour clock on its own:

{{output 04-stuttering/specs/HourClock}}

The depth is {{fact 04-stuttering/specs/HourClock depth}}: the hand needs that many states, counting the first, to visit every hour once. No stuttering step appears in that count, and none needs to. A behavior may repeat any state as often as it likes, but a repeat is never a new state, so the reachable set, the depth and every invariant verdict are the same as if stuttering did not exist. Stuttering matters when you compare specs with each other, which is where the next three lessons go, and when you ask whether something must eventually happen, which is chapter 09. Open `HourClock.tla` and find each piece of the formula in the text: `Init`, `Next`, `vars`, the box and the subscript. Then read `RestingClock.tla` and say out loud why `Rest` is a name and not a behavior.

## PRACTICE

**Warm-up.** A ferry spec with every part except `Spec`. TLC refuses to start without the box; write it.

**Core.** An egg timer rings once and then has nothing left to do, and TLC calls that a deadlock. Write the one action that says the stop is intended, and only after the bell.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 04-01, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "04-01 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 04-01-a
q: Unpack [Next]_vars, and say which steps it allows.
a: Next \/ (vars' = vars): every Next step, plus every step that leaves all the variables in vars unchanged (a stuttering step).
```

```card
id: 04-01-b
q: What does `<<A>>_v` mean, and why is `<<Rest>>_vars` false of every step when Rest is UNCHANGED vars?
a: A /\ (v' # v), an A step that really changes v. A Rest step never changes vars, so no step is both.
```
