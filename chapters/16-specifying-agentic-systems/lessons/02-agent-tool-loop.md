---
id: 16-02
title: AgentToolLoop
minutes: 45
track: core
lab: none
recall: [16-01-a, 03-03-a, 12-04-b]
skills: [intent, abstraction, acceptance]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 16-01 on why fairness does not make a model answer, one from 03-03 on what a pass over zero states shows, and one from 12-04 on what the small-scope hypothesis does and does not claim. The third one decides today's first prediction.

## COMMIT

`specs/AgentToolLoop.tla` is one agent's whole loop. The model may ask for any tool in `Tools = {"search", "pay"}`, or answer. `pay` is in `Risky`, so a request for it waits for a human, who approves or denies that one request. Every tool run is appended to `audit`, a record of which tool ran, after which model call, and under which call's approval. The requirement:

```tla
ApprovedEffects ==
    \A i \in 1..Len(audit) :
        audit[i].tool \in Risky => audit[i].grant = audit[i].call
```

`=>` is read "implies". In words: every run of a risky tool was approved, and approved for the very call that asked for it.

A teammate's copy, `specs/StickyApproval.tla`, saves the human some clicks. After the first approval it sends risky requests straight to the tool, and it keeps the approval for the rest of the session. Their cfg, with `Budget = 1`, passes: no violation, every action fires, the witness is reached.

```commit
id: a
kind: choice
prompt: StickyApproval.budget2.cfg is the teammate's model with Budget = 2 and nothing else changed. What does TLC report?
choice: x | No violation: the budget changes how long a run is, not whether approvals are checked. | misc=model-too-small
choice: y | A violation of ApprovedEffects, once one run has room to ask to pay twice. | correct
choice: z | An error: a second entry in audit breaks TypeOK's bound on its length. | misc=confuses-error-violation
feedback: x | With one model call there is room for one risky request, so "approved once per session" and "approved per request" cannot differ. Ask what the smallest run is in which they could.
feedback: z | TypeOK allows up to Budget entries, so two entries are fine with Budget = 2. And a TypeOK violation would be a violation, not an error: TLC evaluates it like any invariant.
```

```commit
id: b
kind: number
prompt: If TLC finds a violation, how many states does its trace have?
answer: {{fact 16-specifying-agentic-systems/specs/StickyApproval.budget2 trace_states}}
band: exact | Right. Count them in the trace: the start, then one state per step.
band: close | Within 10 %. Recount the steps the shortest bad run needs, then add the starting state.
band: low | Under by more than half. A bad run needs two risky requests, one approval and two tool runs before the audit can hold a stale approval. | misc=model-too-small
band: high | More than double. TLC searches breadth-first, so it prints a shortest bad run, not a tour of the model. | misc=counts-paths-not-states
band: other | If you were one short, you counted steps, not states: the first state is the start, before any step. Otherwise list the steps of the shortest bad run: a model call asking to pay, an approval, the payment, a second request to pay, the second payment. | misc=states-vs-steps
```

## LAB

The teammate's cfg, then the same spec with room for a second call:

```sh
./tla check chapters/16-specifying-agentic-systems/specs/StickyApproval.cfg
./tla check chapters/16-specifying-agentic-systems/specs/StickyApproval.budget2.cfg
```

:::expected 16-specifying-agentic-systems/specs/StickyApproval.budget2

:::reveal a
With `Budget = 1`, no violation in {{fact 16-specifying-agentic-systems/specs/StickyApproval distinct}} distinct states. With `Budget = 2`, `ApprovedEffects` is violated: the second payment runs under the approval granted for the first call.
:::

:::reveal b
The trace has {{fact 16-specifying-agentic-systems/specs/StickyApproval.budget2 trace_states}} states ({{fact 16-specifying-agentic-systems/specs/StickyApproval.budget2 trace_steps}} steps). Its last entry in `audit` shows `call` and `grant` disagreeing.
:::

## REASON

If you picked "no violation", you treated the budget as a performance knob. In this model it is the size of the world. With one model call, a session holds at most one risky request, and "approve once per session" means exactly the same as "approve every request". The bug has nowhere to live.

:::fold Write something before opening: before running anything, how could you have chosen Budget = 2?
Ask what the smallest scenario is in which the two designs differ. Approval per session and approval per request disagree only when one session holds two risky requests. Two risky requests need two model calls. So `Budget = 2` is the smallest model that can tell them apart, and anything smaller is a model in which the teammate is right by construction.
:::

That question, asked before every run, is how you choose constants. Chapter 12's small-scope hypothesis says to start small. It cannot tell you how small is too small. This question can: name the bug you fear, find the smallest run that contains it, and make the constants at least that big.

Now the loop itself. It follows the loop of the course [Build an AI Agent](https://indicogni.com/build-your-own/build-your-agent/), plus the budget check from that course's lesson on knowing when to stop, written as five steps and their actions:

| Step in the loop | Action in the spec |
|---|---|
| Call the model with the conversation so far | `CallModel`, with the oracle `\E r \in Replies` |
| Run the tool it asked for | `RunTool`, after `Approve` when the tool is risky |
| Feed the tool's result back | `RunTool` returns the phase to `"model"` |
| Check the budget | `CallModel` needs `calls < Budget`; `OutOfBudget` stops |
| Stop on an answer | `CallModel` with reply `"answer"`, then `Halt` |

The spec says nothing about what the tool returns or what the model makes of it. Those details are where the agent's usefulness lives, and for this requirement, approval per request, none of them change which runs are safe. Lesson 16-04 is where tool output matters.

:::fold Write something before opening: a human denies the payment. What may the model do next, and what stops it from asking forever?
`Deny` sends the refusal back to the model, and the model is an oracle: it may ask for `pay` again at once. Nothing in the spec makes it accept a no. What bounds the asking is the budget, because every request costs a model call, so a human sees at most `Budget` approval prompts in one run. Lesson 16-04 says why a limit on prompts matters to the person answering them.
:::

`AgentToolLoop.live.cfg` checks `EventuallyDone` under `FairSpec` and passes, in {{fact 16-specifying-agentic-systems/specs/AgentToolLoop.live distinct}} distinct states. Read the fairness before you trust that. Weak fairness on `Next` covers every action, including `Approve` and `Deny`, so in the approval phase it says that the human eventually answers, one way or the other. It does not say which. That is a fair description of a harness with an approval timeout that counts as a denial. It is not a fair description of a harness that waits on a person who has gone home, and that harness can hang in the approval phase. If yours has no timeout, the honest spec has no fairness on `Approve` or `Deny`, and then nothing in it makes a waiting request end.

:::fold Write something before opening: why does ApprovedEffects look at a log of the past instead of at the current state?
Because the question is about the past. "Was this payment approved for this request?" cannot be read off the state after the payment: by then the request is gone. `audit` is a *history variable*: it records what happened, and nothing in the spec reads it to decide what happens next. A requirement about history needs history in the state.
:::

:::math src=chapters/16-specifying-agentic-systems/specs/AgentToolLoop.tla
Adding a history variable does not change what the system can do. No action of `AgentToolLoop` has a guard that reads `audit`, so the runs of the other variables are the same with or without it. It only makes visible, in each state, a fact about the steps that led there, so that an invariant can talk about it.
:::

The approval is the interesting design decision. `grant` records *which call* a human approved, not only *that* someone approved. With only a Boolean `approved`, you could not even state the requirement: in the sticky design, the second payment really does run with an approval on record. It is the wrong approval. A requirement is only as sharp as the variables it is written over.

The same goes for what an approval covers. `grant` ties an approval to a call, not to the arguments of that call, as the box below admits. If your approval screen shows an amount, the spec that checks it needs the amount in `pending` and in `audit`, and a requirement that the amount that ran is the amount that was approved.

:::did-not-show
The models had `Tools = {"search", "pay"}` and `Budget` of one or two calls. They did not model tool arguments: approving "pay 10" and then running "pay 1000" is the same `pay` here. They did not model the human: `Approve` and `Deny` are free choices. `Risky` is a constant you chose; a dangerous tool left out of it never meets the gate.
:::

:::doesnt-buy
The checks say that every risky tool run was approved for its own request, in these models. They do not say the human understood what they approved, that the approval screen showed the real arguments, or that `Risky` lists every tool that can hurt someone. An approval gate is a protocol between the harness and a human; the spec checks the harness's half.
:::

## IN YOUR EDITOR

The loop and its teammate's copy are in `chapters/16-specifying-agentic-systems/specs/`. Check this lesson's exercises with:

```sh
./tla check 16-02
```

The correct loop, with `Budget = 2`, every action firing and both witnesses reached:

{{output 16-specifying-agentic-systems/specs/AgentToolLoop}}

When you review an agent harness, find the step that stops the loop and the step that gates side effects, and ask of each: what exactly does it remember, and for how long? The sticky design is a memory bug of exactly that kind: an approval that lives longer, and covers more, than the request it was given for.

If you model your own harness, do it in `my-system/` (a private repository). Don't paste your harness, prompts or tool list into third-party AI tools without your organisation's approval (see 00-04).

## PRACTICE

**Warm-up.** The loop in the starter cannot stop when the budget runs out. Write the budget check.

**Core.** One step past the lesson: a teammate lets the model correct a payment's amount after the human approved it. Write the requirement that an approval covers the amount, and a cfg big enough to catch the design.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 16-02, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "16-02 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 16-02-a
q: A teammate's agent passes its approval invariant with Budget = 1. Why might that pass mean nothing?
a: With one model call, a session holds at most one risky request, so a design that approves once per session cannot differ from one that approves every request. The model is too small for the bug to exist.
```

```card
id: 16-02-b
q: Why does AgentToolLoop record which call an approval was for, instead of a Boolean "approved"?
a: A Boolean cannot tell a fresh approval from a stale one. Recording the call number lets the invariant demand that each risky run was approved for the request that asked for it.
```
