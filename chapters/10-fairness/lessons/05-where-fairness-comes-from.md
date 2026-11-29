---
id: 10-05
title: Where fairness comes from
minutes: 45
track: essentials
lab: none
recall: [08-02-b, 07-02-a, 10-04-b]
skills: [hostile-env, intent, evidence]
milestone: 4
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 08-02 on why loss is free for invariants, one from 07-02 on what one PlusCal step is, and one from 10-04 on reading a liveness pass that rests on strong fairness. Chapter 08 left you a warning: when you add fairness, check that you have not quietly made your network reliable. Today you check.

On the essentials track? This lesson puts fairness on PlusCal processes and reads their translation; PlusCal is chapter 07, which that track skips. Read the recaps of 07-01 and 07-02 in `chapters/07-pluscal/CONCEPTS.md` first.

## COMMIT

The task board is back, cut down to one open task and two workers. `specs/SilentLossBoard.tla` uses chapter 08's network: `net` is the set of claims ever sent, and receiving a claim leaves it there. A claim nobody ever reads has, in effect, been lost. Without fairness, `SilentLossBoard.live.cfg` shows exactly that: both workers ask, and nothing happens for ever. Now add weak fairness on receiving:

```tla src=chapters/10-fairness/specs/SilentLossBoard.tla
WFSpec == Spec /\ \A w \in Workers : WF_vars(Receive(w))
```

```commit
id: a
kind: choice
prompt: SilentLossBoard.wf.live.cfg checks EventuallyClaimed (once anyone asks, the task eventually has an owner) against WFSpec. What does TLC report?
choice: x | A violation: the network can still lose both claims. | misc=loss-needs-action
choice: y | No violation. | correct
choice: z | A violation: Receive is only enabled now and then, so weak fairness cannot force it. | misc=enabled-sometimes-is-enough
feedback: x | In this spec, loss is not an action; it is a claim that stays in net and is never read. Ask whether weak fairness still allows "never read" for a claim that stays readable.
feedback: z | Nothing ever leaves net, and owner stays NoOne until someone receives. So from the first Request on, Receive stays enabled in every state until it happens.
```

`specs/TaskBoard.tla` makes loss an action instead. `Lose(w)` takes a claim out of the network; `Retry(w)` is a worker's timeout firing, which sends the claim again while the task is still open. `WFSpec` there puts weak fairness on `Receive` and on `Retry`, and none on `Lose` or `Request`.

```commit
id: b
kind: choice
prompt: TaskBoard.wf.live.cfg checks EventuallyClaimed against that WFSpec. What does TLC report?
choice: x | No violation: retries keep putting the claim back, and weak fairness on Receive then delivers it. | misc=enabled-sometimes-is-enough
choice: y | A violation: a lasso in which every claim sent is lost, and the workers keep resending. | correct
choice: z | A violation: a lasso in which the workers give up and stop resending. | misc=fairness-defs-vague
feedback: x | After each Retry, Receive is enabled. After each Lose, it is not. Weak fairness asks for an action that is enabled continuously.
feedback: z | Weak fairness on Retry rules that out: while a worker's claim is out of the network and the task is open, Retry stays enabled until it happens or the task is claimed.
```

## LAB

No browser lab today. Run the two checks from the repository root:

```sh
./tla check chapters/10-fairness/specs/SilentLossBoard.wf.live.cfg
./tla check chapters/10-fairness/specs/TaskBoard.wf.live.cfg
```

:::expected 10-fairness/specs/TaskBoard.wf.live

:::reveal a
No violation of `EventuallyClaimed`, in {{fact 10-fairness/specs/SilentLossBoard.wf.live distinct}} distinct states, with every action firing and the witness `BothInFlight` reached. The task is always claimed, on a network that was supposed to lose claims.
:::

:::reveal b
A violation: a lasso of {{fact 10-fairness/specs/TaskBoard.wf.live trace_states}} states. In the loop the network drops every claim, the workers resend, and the board never reads one. `TaskBoard.live.cfg` uses `LiveSpec`, with strong fairness on `Receive`, and finds no violation in {{fact 10-fairness/specs/TaskBoard.live distinct}} distinct states.
:::

## REASON

If you picked a violation for the first question, you remembered chapter 08 correctly and missed what fairness did to it. In `SilentLossBoard` a lost claim is a claim that sits in `net` unread for ever. While the task is open, every claim in `net` stays readable, so its `Receive` stays enabled, and weak fairness forces some claim to be read. The one thing loss could do here, keep the task open for ever, is gone. The pass is honest about the formula and dishonest about the network. You asked "is the task claimed on a lossy network?" and checked "is it claimed on a network that delivers everything?"

:::math src=chapters/10-fairness/specs/SilentLossBoard.tla
In a set network, loss costs nothing because "never received" and "lost" look the same to every invariant. Fairness on `Receive` breaks that: it rules out "never received". A spec that wants loss and fairness on delivery at the same time needs an explicit action that makes the message unreadable, such as `TaskBoard`'s `Lose`.
:::

With `Lose` in the spec, the flicker from 10-03 returns in a new costume. Every `Retry` enables `Receive`; every `Lose` disables it. Weak fairness asks for continuous enabling and gets none, so the scheduler, now playing the network, wins:

{{trace 10-fairness/specs/TaskBoard.wf.live}}

Strong fairness on `Receive` closes the gap: a claim that keeps being sent is eventually received. That is `LiveSpec`, and it passes. But every fairness conjunct is a promise about the world, so ask the question this lesson is named for. What in a real system makes it true?

:::fold Write something before opening: name a real situation in which "a claim that is sent again and again is eventually received" is false.
A network partition that never heals: the worker's side of the network can reach nothing, however often it resends. A firewall rule that drops every packet to the board. A board that is down for good. In each case the strong fairness is false, the liveness property is false, and that is the right answer. The model's claim is "if the network drops copies only now and then, and the worker keeps resending, the task is claimed". The *if* is the fairness, and it belongs in the design document, not only in the spec.
:::

Every fairness conjunct in this chapter can be traced to a mechanism, or to nothing:

| Conjunct | Mechanism that keeps the promise | What breaks it |
|---|---|---|
| `WF` on a thread's own step | A preemptive scheduler that gives every runnable thread a time slice | A crashed or paused process; a thread kept off the CPU by higher priorities |
| `WF` on `Retry` | A timer that keeps firing while the task is open | A worker that crashes, or a retry budget that runs out |
| `SF` on `Receive`, with retries | A network that drops copies at random, not all of them for ever (random loss makes this true with probability 1; `SF` is how the spec records it) | A partition that never heals |
| `SF` on `Acquire` | Nothing in a plain spin lock; a lock that queues its waiters | Real hardware: a spinning thread can lose every race |
| Any fairness on `Request` or `GetHungry` | Nobody: these are the environment's choices | Every user who stops asking |

The fourth row is the one to remember. Strong fairness on `Acquire` is a promise no ordinary lock makes. The fix is a design, not a conjunct: make waiting processes queue, so that once the lock is free the head of the queue stays able to enter until it does. Then weak fairness is enough, and the first row of the table is its mechanism: still an assumption to write down, but a far smaller one. The AI item `10-ai3` claims exactly that for a queue lock, and the Stretch asks you to build a ticket lock with the same property.

PlusCal writes fairness on the process line. In `specs/TaskBoardPlusCal.tla`, the workers are a `fair process`, the courier that carries claims to the board is a `fair+ process`, and the network that drops them is a plain `process`. `fair` is weak fairness on the whole process, all its labels together; `fair+` is strong fairness; no keyword means no fairness. A label written with a minus, as in the workers' `Claim:-`, is left out of its process's fairness: nobody has to ask. The translator turns those words into conjuncts of `Spec`.

:::fold Write something before opening: write the `Spec` the translator produces for those three process lines. Where does the quantifier over workers go?
```tla src=chapters/10-fairness/specs/TaskBoardPlusCal.tla
Spec == /\ Init /\ [][Next]_vars
        /\ \A self \in Workers : WF_vars((pc[self] # "Claim") /\ Worker(self))
        /\ SF_vars(Courier)
```

One weak fairness condition per worker, with the quantifier outside `WF`, as 10-02 recommended; `pc[self] # "Claim"` is what `Claim:-` produced, so the condition covers the resends and not the first claim. One strong fairness condition for the courier. Nothing at all for the network: a plain `process` adds no conjunct. `Worker(self)` and `Courier` are the translator's names for "any step of that process", the disjunction of its labels.
:::

:::lying
`TaskBoardPlusCal.live.cfg` finds no violation of `EventuallyClaimed`, in {{fact 10-fairness/specs/TaskBoardPlusCal.live distinct}} distinct states, and its coverage line says every action fired, `Drop` included. The network process has no fairness, and it can drop any claim at any moment. Is TLC ignoring the drops, or ignoring the missing fairness? Predict before reading on.

Neither. No fairness on a process means it *may* stop, not that it never runs: TLC explored every interleaving in which `Drop` fires, as often as it likes. What the network cannot do is win for ever, because the courier is strongly fair and the workers keep resending, so delivering keeps becoming possible and must eventually happen. An unfair process is the hostile scheduler's favourite tool, and it was given every chance.
:::

:::did-not-show
TLC checked one task and two workers under the fairness each cfg names. It did not check that any real network, timer or scheduler provides that fairness; the table above is an argument, not a check. Nothing here measures time, so "eventually" may mean after a million lost packets. A real timeout's length, and a retry budget that runs out, are outside the model.
:::

## IN YOUR EDITOR

Check this lesson's exercises and the specs it uses with:

```sh
./tla check 10-05
```

The PlusCal board:

{{output 10-fairness/specs/TaskBoardPlusCal.live}}

When you write `fair` or `fair+` in PlusCal, add a comment on the same line naming the mechanism: `fair process Worker \in Workers  \* the worker's timer keeps firing`. A process line with no comment and no keyword should be part of the environment.

## PRACTICE

**Warm-up.** The PlusCal courier is weakly fair, and the network can still starve the board. Change one keyword.

**Core.** A shop's server sends a webhook over a network that loses requests. Write `Lose`, the retry, and the least fairness that gets the order confirmed.

**Stretch.** A ticket lock from a skeleton, cfg included, live under weak fairness alone.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 10-05, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "10-05 check your explanation" in `HINTS.md`.

## YOUR SYSTEM

Milestone 4: one liveness property, the fairness it needs, and the real mechanism behind that fairness.

Keep this work in `my-system/`, which Git ignores, and in a private repository. Strip names and identifiers before you share any of it, and do not paste proprietary designs or customer data into third-party AI tools without your organisation's approval.

1. Write one liveness property of your system in a sentence: something that must eventually happen, such as "every accepted order is eventually shipped or refunded". Then write it with `~>` or `<>`.
2. Put it in a `.live.cfg` and check it with no fairness. Read the stuttering counterexample: it is the system doing nothing.
3. Add fairness one conjunct at a time. Sort each action into the three groups from 10-04 first. After each conjunct, run the check and read the new counterexample.
4. For every conjunct in the passing version, write one line in `my-system/DECISIONS.md`: the sentence it stands for, the component that makes it true (scheduler, timer, retry loop, queue), and what would break it. If you used `SF`, say why `WF` was not enough.

Tick milestone 4 in `my-system/MILESTONES.md` when the check passes with a witness reached and every conjunct has its line.

## CARDS

```card
id: 10-05-a
q: Give a real mechanism behind each: weak fairness on a worker's retry, and strong fairness on receiving a message that is resent.
a: A timer that keeps firing while the task is open (broken by a crash or a retry budget). A network that drops copies at random rather than all of them for ever (random loss gives delivery with probability 1, which SF records as certain; broken by a partition that never heals).
```

```card
id: 10-05-b
q: A set network leaves messages in the set, so loss is free. What happens to that loss when you add weak fairness on Receive?
a: It disappears for every message that stays receivable: its receive stays enabled, so weak fairness forces it to happen. To keep a lossy network under fairness, add an explicit Lose action that takes the message out.
```
