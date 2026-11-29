---
id: 16-01
title: The model is an oracle
minutes: 45
track: core
lab: none
recall: [10-02-a, 10-03-a, 09-01-a]
skills: [abstraction, intent, hostile-env]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 10-02 on weak fairness, one from 10-03 on strong fairness, and one from 09-01 on safety and liveness. All three come back within the first ten minutes: this lesson is fairness meeting a component that has no obligations at all.

## COMMIT

You cannot put a language model in a spec. Its weights do not fit, and a spec could not use them if they did. What you can put in is the set of things it might say. Here is the whole model, as `specs/OracleLoop.tla` sees it:

```tla
CallModel ==
    /\ phase = "model"
    /\ \E r \in Replies :
          /\ reply' = r
          /\ phase' = IF r = "answer" THEN "done" ELSE "tool"
```

`\E r \in Replies` is read "there exists an `r` in `Replies`". The cfg sets `Replies = {"tool", "answer"}`. After a `"tool"` reply, `RunTool` runs the tool and hands the loop back to the model. There is no budget yet. The spec the cfg checks is

```tla
FairSpec == Spec /\ WF_vars(Next)
```

and the requirement is `EventuallyDone == <>(phase = "done")`, read "eventually, the phase is done".

```commit
id: a
kind: choice
prompt: OracleLoop.live.cfg checks EventuallyDone under FairSpec, weak fairness on Next. What does TLC report?
choice: x | No violation: weak fairness keeps the loop moving, so it reaches "done". | misc=busy-means-live
choice: y | No violation: "answer" is one of the replies, so sooner or later TLC picks it. | misc=oracle-is-random
choice: z | A violation: a lasso in which the model asks for the tool forever, and every step is fair. | correct
feedback: x | Weak fairness promises that the loop keeps taking steps. Calling the model and running the tool are steps. A loop that does nothing else is moving the whole time.
feedback: y | TLC does not pick. It explores every reply in every state, and a behavior in which the model never says "answer" is one of the behaviors the spec allows.
```

A teammate suggests a sharper assumption: make the answer itself fair.

```tla
ModelAnswers ==
    /\ CallModel
    /\ reply' = "answer"

WeakOracleSpec == FairSpec /\ WF_vars(ModelAnswers)
```

```commit
id: b
kind: choice
prompt: OracleLoop.weak.cfg checks EventuallyDone under WeakOracleSpec, which adds weak fairness on ModelAnswers. What does TLC report?
choice: x | The same violation as before: the lasso still satisfies every fairness condition. | correct
choice: y | No violation: the answer step is fair now, so it must happen. | misc=enabled-sometimes-is-enough
choice: z | An error: fairness can only be put on Next. | misc=confuses-error-violation
feedback: y | Weak fairness on an action forces it only if the action stays enabled from some point on. Ask whether ModelAnswers stays enabled while the loop runs the tool.
feedback: z | WF_vars works on any action, including a part of Next. The cfg runs, and the result is a verdict about EventuallyDone, not a complaint about the formula.
```

## LAB

Run the two cfgs from the commits, then a third that uses strong fairness:

```sh
./tla check chapters/16-specifying-agentic-systems/specs/OracleLoop.live.cfg
./tla check chapters/16-specifying-agentic-systems/specs/OracleLoop.weak.cfg
./tla check chapters/16-specifying-agentic-systems/specs/OracleLoop.strong.cfg
```

:::expected 16-specifying-agentic-systems/specs/OracleLoop.live

:::reveal a
`EventuallyDone` is violated. The trace is a lasso of {{fact 16-specifying-agentic-systems/specs/OracleLoop.live trace_states}} states: the model asks for the tool, the tool runs, and the run returns to the state where the tool is about to run, forever. Every step in it is a real step, so weak fairness on `Next` is satisfied the whole time.
:::

:::reveal b
The same lasso, again a violation. `ModelAnswers` is enabled only while the phase is `"model"`. Every time the loop runs the tool, it is disabled again, so it is never enabled continuously, and weak fairness asks for nothing.
:::

## REASON

If you picked "weak fairness keeps the loop moving", you read *fair* as *eventually does the right thing*. Fairness never says that. It says what must happen if something stays possible.

:::fold Write something before opening: in the lasso, which step was possible forever and never taken?
None was possible forever. In the state where the model is called, `ModelAnswers` is possible; one step later, in the tool phase, it is not. Weak fairness on an action needs that action to be enabled at every step from some point on. This one blinks: enabled, disabled, enabled. The lasso is fair.
:::

Here is the idea underneath. `\E r \in Replies` is not a coin flip. TLC has no dice. A nondeterministic choice says "any of these may happen", and TLC follows every branch, so the spec allows the behavior in which the model gives the worst reply every single time. That is not pessimism for its own sake. A model you call through an API gives you no promise about its next reply, and an oracle is the honest way to write "no promise". Treat it like a hostile environment, the way chapter 08 treated the network.

:::fold Write something before opening: your model can also refuse. Where does a refusal go in this spec, and what must the loop do with it?
Into `Replies`, as one more value, and then into `CallModel`, which must say which phase a refusal leads to. That second part is the design decision. Send it to `"done"` and a refusal ends the run like an answer does; send it back to the model and the loop asks again, which is a retry and needs a bound. Writing the oracle forces the question, because every reply needs somewhere to go. Look at the `IF` in `CallModel`: a refusal added to `Replies` and to nothing else would be treated as a request for the tool, silently.
:::

So how does an agent loop ever finish? There are two honest ways, and one dishonest one.

The first is a **budget**. `specs/BudgetLoop.tla` counts model calls and adds one action that the harness, not the model, takes:

```tla
OutOfBudget ==
    /\ phase = "model"
    /\ calls = Budget
    /\ phase' = "done"
    /\ UNCHANGED << reply, calls >>
```

With `Budget = 3` and nothing but weak fairness on `Next`, `BudgetLoop.live.cfg` passes: termination now follows from the counter plus weak fairness on `Next`. Nothing is assumed about what the model says. The model may ask for tools all it likes; the counter does not care. Weak fairness does assume that each call to the model or the tool returns, because each is one step here: true of a harness whose calls time out, false of one that waits forever.

:::fold Write something before opening: the budget made EventuallyDone pass. Name one thing the user wanted that it does not give them.
An answer. `OutOfBudget` sets the phase to `"done"` without one, and `EventuallyDone` cannot tell the two endings apart: it says the loop stops, not how. That is why `BudgetLoop.live.cfg` names two witnesses. `Answered` shows that some run ends with the model's answer; `BudgetSpent` shows that some run ends with the counter. A loop that gave up on every run would satisfy `EventuallyDone` equally well. If you care which ending happened, and your user does, record it in a variable and write a property about it.
:::

The second is an **assumption about the model**, written as strong fairness:

```tla
OracleSpec == FairSpec /\ SF_vars(ModelAnswers)
```

:::math src=chapters/16-specifying-agentic-systems/specs/OracleLoop.tla
`WF_vars(A)` says: if `ENABLED <<A>>_vars` holds at every step from some point on, then infinitely many `<<A>>_vars` steps occur. `SF_vars(A)` weakens the condition to "enabled infinitely often": a weaker hypothesis, so strong fairness is the stronger assumption. `ModelAnswers` is enabled every time the loop returns to the model, which is infinitely often in the lasso, so strong fairness rules the lasso out and weak fairness does not.
:::

`OracleLoop.strong.cfg` passes, with both witnesses reached. Do not stop there. Strong fairness on `ModelAnswers` is a claim about the world: "a model that is asked again and again cannot avoid answering forever". Is that true of yours? If the harness sends the same context every time and the model is configured to be deterministic, the same question gets the same reply, and the claim is false. It becomes believable only when something changes between calls, such as a tool result appended to the context, and even then it is an assumption, not a fact. Write it down next to the spec, with the reason you believe it. The budget needs a smaller defence: only that every call returns.

:::fold Write something before opening: a teammate writes OracleSpec == FairSpec /\ <>(phase = "done"). What will TLC say?
It passes. `OracleLoop.assumed.cfg` runs exactly that, under the name `AssumedSpec`, and TLC finds no violation in {{fact 16-specifying-agentic-systems/specs/OracleLoop.assumed distinct}} distinct states, with both witnesses reached. You have assumed the requirement and then checked it. Fairness conditions on actions say how the world behaves; `<>(phase = "done")` says how the run must end, which is the thing you were supposed to show.
:::

:::tlc src=chapters/16-specifying-agentic-systems/specs/OracleLoop.assumed.cfg
TLC accepts temporal formulas other than `WF` and `SF` as conjuncts of the spec it checks, and then checks liveness properties only against the behaviors that satisfy them; invariants are still checked in every reachable state. Nothing in TLC warns you that a conjunct restates the property. Keep the fairness part of a spec to `WF` and `SF` on named actions, and justify each one in a comment.
:::

:::did-not-show
These runs used `Replies = {"tool", "answer"}`: one reply that continues and one that stops. A real model can also return a malformed reply or call a tool that does not exist; the review in this chapter adds the first. The budget model counts calls, not tokens or money. No run said anything about time: "eventually" has no deadline, and a loop that stops after a million calls satisfies `EventuallyDone`.
:::

:::doesnt-buy
This checks a small model of the harness: not the harness code (chapter 14), and not the model's judgement. A passing `EventuallyDone` under the budget says the loop stops. It says nothing about whether the answer is right, whether the budget is enough to get one, or whether the model's choices were sensible. The model's judgement is outside the spec by construction: an oracle allows every reply, including the wise ones and the absurd ones.
:::

## IN YOUR EDITOR

The specs are in `chapters/16-specifying-agentic-systems/specs/`. Check this lesson's exercises with:

```sh
./tla check 16-01
```

The budgeted loop, with weak fairness and nothing assumed about what the model says:

{{output 16-specifying-agentic-systems/specs/BudgetLoop.live}}

When you specify a loop of your own, write the oracle first and the fairness last. List every reply the real component can give you, including the unhelpful ones. Then ask what makes the loop stop. If the answer is "the model will eventually cooperate", look for a counter you can add instead.

## PRACTICE

**Warm-up.** A research assistant's loop has a model that always answers at once. Make it an oracle.

**Core.** Another loop: a coding agent that writes patches until the tests pass, with no limit on attempts, and a blank cfg. Find the step the model's choice lives in, state the one assumption about it that makes the loop stop, and check it.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 16-01, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "16-01 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 16-01-a
q: An agent loop has weak fairness on Next and no budget. Why can TLC still find a run that never stops?
a: Weak fairness only forces steps to keep happening. Calling the model and running a tool are steps, so a model that asks for a tool forever gives a fair run that never stops.
```

```card
id: 16-01-b
q: TLC passes EventuallyDone under SF_vars(ModelAnswers). An AI summary says "the agent is guaranteed to terminate". What is missing?
a: The pass depends on an assumption about the model: that it cannot avoid answering forever. The summary must state that assumption and why it holds; a budget gives termination without assuming anything about what the model says.
```
