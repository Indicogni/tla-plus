---
id: 09-01
title: The prefix judge
minutes: 42
track: essentials
lab: lasso
lab_model: 09-eventually/specs/StuckLight.live
recall: [03-02-a, 01-03-a, 03-05-b]
skills: [intent, counterexamples]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 03-02 (why an invariant's trace stops at the bad state), one from chapter 01 (why a behavior never ends), and one from 03-05 (what `CHECK_DEADLOCK FALSE` changes). Hold the first two side by side today: a trace that stops, and a behavior that does not.

## COMMIT

Here is a log from a server, one line per state. A request arrives in the first state. Five more states follow, and none of them contains a response.

```text
state 1: request received
state 2: worker busy
state 3: worker busy
state 4: cache refreshed
state 5: worker busy
state 6: worker busy
```

```commit
id: a
kind: choice
prompt: A request arrives, then five more states pass with no response. Can a finite log like this show that the server will never respond to the request?
choice: x | No. No finite log can show "never responds". | correct
choice: y | Yes. Five quiet states after a request is long enough to call it. | misc=safety-liveness-vague
choice: z | Yes, if the log shows the worker idle in every one of those states. | misc=safety-liveness-vague
feedback: y | "Long enough" is a timeout, and the claim never mentioned one. Whatever number you pick, the claim was about never, not about that number.
feedback: z | Idle in those states says nothing about the states after them, and "never" is a claim about all of those. When TLC refutes a claim like this, it prints something that is not a finite log at all. That is the LAB.
```

The teammate who owns the crossing at the end of the street sent three requirements for its traffic light.

```commit
id: b
kind: choice
prompt: Which of these requirements can never be refuted by any finite stretch of the light's behavior?
choice: x | The light is never green both ways at once. | misc=safety-liveness-vague
choice: y | A waiting direction gets a green within three changes of the light. | misc=safety-liveness-vague
choice: z | East-west gets a green light again and again, forever. | correct
feedback: x | A crash between two green lights happens in one particular state. Show the states up to it and the requirement is refuted, whatever comes after. That is the signature of a safety property.
feedback: y | The deadline makes it refutable: three changes without a green is a finite stretch you can point at. A requirement with a bound is a safety property, however much it sounds like "eventually".
```

## LAB

`specs/StuckLight.tla` is a teammate's copy of `specs/TrafficLight.tla` whose behavior differs in one line. Run its safety cfg, then its liveness cfg:

```sh
./tla check chapters/09-eventually/specs/StuckLight.cfg
./tla check chapters/09-eventually/specs/StuckLight.live.cfg
```

The second run:

:::expected 09-eventually/specs/StuckLight.live

:::lab lasso model=09-eventually/specs/StuckLight.live caption="What you're looking at: every state the stuck light can reach, one node each, with its steps as arrows. TLC's counterexample starts at the first state, and its last step points back."
:::

Read the last line of the trace twice. It does not name a new state. It points back.

:::reveal a
No. The log is a finite prefix of a behavior that has no end, and any finite prefix can be continued with a response in the very next state. A finite log can refute "the server never responds" (show one response). It can never refute "the server eventually responds". TLC is in the same position, which is why the stuck light's counterexample ends in `back to state 1` instead of a last state.
:::

:::reveal b
East-west "again and again, forever". No finite stretch can refute it, because east-west's next green might come one step after the stretch ends. The other two are safety properties. Each one is refuted by a finite stretch you can point at: the state with two greens, or three changes with no green. The deadline is what makes the second one safety.
:::

## REASON

If you picked "five quiet states is long enough", you did what every on-call engineer does at 3 a.m.: you replaced "never" with a timeout. Timeouts are useful. They are also a different requirement.

Here is a way to make the difference sharp. Imagine a judge who is shown only the first k states of a behavior, any k you like, and must decide whether the behavior breaks a requirement. Call it the prefix judge.

:::fold Write something before opening: the requirement is "never green both ways". When can the prefix judge convict?
As soon as the prefix contains a state with two greens. Nothing after that state can undo it: the crash already happened. And if the behavior really does break the requirement, there is such a state at some finite position, so some prefix is long enough to convict.
:::

That is a **safety property**: every behavior that breaks it has a finite prefix that already breaks it, whatever comes next. "Something bad happens" is something you can point at. Every invariant you wrote in chapters 03 to 08 is a safety property, and that is why TLC's traces for them stop: 03-02 showed that the trace ends at the first bad state, because the prefix up to it is all the evidence there is.

:::fold Write something before opening: the requirement is "east-west gets a green, again and again". When can the prefix judge convict?
Never. Take any prefix, as long as you like, with no east-west green in it. It might be the opening of a behavior in which east-west goes green in the very next state. The judge cannot rule that out, so the judge cannot convict.
:::

That is a **liveness property**: every finite prefix can be continued into a behavior that satisfies it. "Something good eventually happens" can always still happen. The two definitions are precise, and they split cleanly:

:::math src=chapters/09-eventually/specs/TrafficLight.tla
A property is a set of behaviors. It is a *safety* property when every behavior outside the set has a finite prefix all of whose continuations are outside the set too. It is a *liveness* property when every finite prefix has at least one continuation inside the set.
:::

Alpern and Schneider showed in 1985 that every property is the intersection of one safety property and one liveness property; the paper is under "Read more" in `CONCEPTS.md`. "Every request gets exactly one answer" is "no request ever gets a second answer" (safety) and "every request gets an answer eventually" (liveness).

Now look at the stuck light again, with the prefix judge's eyes. Its trace has {{fact 09-eventually/specs/StuckLight.live trace_states}} states. The working light, `specs/TrafficLight.tla`, has exactly one behavior apart from stuttering steps, because in every state exactly one real step is possible, and an assumption in its `Spec` (see the callout below) rules out freezing. (Stuttering steps repeat a state, and by the frame-rate test of 04-04 no property in this chapter can tell them apart.) Here is its start, up to east-west's first green, produced by breaking it on purpose (03-03):

{{trace 09-eventually/specs/TrafficLight.firstew}}

Its first three states are the stuck light's three states. No finite prefix of the stuck light's behavior convicts it: continue any prefix with a light that hands over the turn, and the result gives east-west a green again and again. Only the whole infinite behavior refutes it, so TLC prints the whole behavior in the only form that fits on a page: a finite path, then a step back to an earlier state. Go round the loop forever and east-west is red forever. Lesson 09-03 is about that shape.

:::tlc src=chapters/09-eventually/specs/StuckLight.live.cfg
Liveness properties go after `PROPERTY` in the cfg, never after `INVARIANT`. From this chapter on, the course keeps them in their own cfg, `<Module>.live.cfg`, next to the safety cfg `<Module>.cfg`. The `Spec` of `TrafficLight` also has a conjunct you have not met: `WF_vars(Next)`. For now, read it as "the light does not freeze while it can still change". Lesson 09-04 takes it apart, and chapter 10 derives it.
:::

One more consequence of the definitions. "A waiting direction gets a green within three changes" sounds like liveness, but it has a deadline, and a deadline turns "eventually" into something you can point at: three changes with no green. Bounded response is safety. Unbounded response is liveness. When a design document says "promptly", ask which one it means, because only one of them can be checked as an invariant, once the spec counts the changes since the request.

:::lying
**TLC says:** `StuckLight.cfg` finds no violation of `TypeOK` or `OneWayAtATime`, every action fires, and the witness `NSGreen` is reached. A light that never gives east-west a green passes a check with full coverage.

**Predict before you read on:** why does no invariant notice?

**What is going on:** every invariant is a safety property, and the stuck light is perfectly safe. It never shows two greens; it never does anything bad at all. Its bug is that something good never happens, and no state, taken alone, is the bad one. The run reports {{fact 09-eventually/specs/StuckLight distinct}} distinct states against {{fact 09-eventually/specs/TrafficLight distinct}} for the working light: the numbers knew, but no claim asked.
:::

:::did-not-show
The liveness check covers one crossing with two directions, in a model with no time: "again and again" means at some later step, not within a minute. It assumes the light never freezes while it can change (`WF_vars(Next)`), and it says nothing about a controller that crashes. A passing liveness check on one finite model is not evidence that a real controller with timers and sensors behaves the same way.
:::

## IN YOUR EDITOR

The two lights are `chapters/09-eventually/specs/TrafficLight.tla` and `chapters/09-eventually/specs/StuckLight.tla`. Check this lesson's exercises with:

```sh
./tla check 09-01
```

The stuck light's safety run, which passes:

{{output 09-eventually/specs/StuckLight}}

## PRACTICE

**Warm-up.** Fix the stuck light, so that its liveness cfg passes as well as its safety cfg.

**Core.** A help desk manager's requirement mixes a safety half and a liveness half. Write each half as its own formula, then make both pass on the real desk, each fail on the broken desks the course supplies, and the liveness half pass on a desk where the customer may stop asking. The liveness half needs `~>`, from lesson 09-02: do this Core after 09-02.

Before you write the Core, decide for each half: if it were broken, could you show the breakage with a finite trace?

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 09-01, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "09-01 check your explanation" in `HINTS.md`. Then, under the optional "A system at my job with the same shape", write one requirement from a system you work on that has a deadline, and one that says only "eventually". Which could a finite log refute?

## CARDS

```card
id: 09-01-a
q: What makes a property a safety property, and what makes it a liveness property?
a: Safety: every violating behavior has a finite prefix that already violates it, whatever comes next. Liveness: every finite prefix can still be continued into a behavior that satisfies it.
```

```card
id: 09-01-b
q: "Every request is answered within three changes of state." Safety or liveness?
a: Safety. The deadline makes a violation finite: three changes of state with no answer. Without the deadline it would be liveness.
```
