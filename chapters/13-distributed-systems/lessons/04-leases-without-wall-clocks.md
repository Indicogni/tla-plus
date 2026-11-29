---
id: 13-04
title: Leases without wall clocks
minutes: 44
track: core
lab: trace-theater
lab_model: 13-distributed-systems/specs/LeaseLock
recall: [13-03-a, 13-01-b, 10-02-a]
skills: [hostile-env, abstraction]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 13-03 (why two leaders can exist at once), one from 13-01 (what fairness cannot fix) and one from 10-02 (weak fairness, written out). The first one is the problem this lesson solves; the other two come back in the Mixed item.

## COMMIT

Lesson 13-03 ended with a leader that does not know it has been replaced. If two writers on one disk is a disaster, you need a stronger rule: nobody acts until the old holder has certainly stopped. The usual tool is a *lease*. A lock server grants one client the right to act alone for a fixed time. The server will not grant again until that time is up, and the client stops acting when its own copy of the time runs out.

TLA+ has no clock. Time is whatever variables you give it. `specs/LeaseLock.tla` gives each clock a countdown: `serverLeft` is how many ticks the server thinks are left, and `clientLeft[c]` is how many client `c` thinks it has. `Tick` is one tick of real time, seen by every clock. `SlowTick` is a tick that the server's clock sees and the clients' clocks miss, at most `MaxDrift` times per lease.

```tla
SlowTick ==
    /\ serverLeft > 0
    /\ drift < MaxDrift
    /\ serverLeft' = serverLeft - 1
    /\ drift' = drift + 1
    /\ UNCHANGED << holder, clientLeft >>
```

When a client gets the lease, it starts its own count `Margin` ticks short, to stay on the safe side. The claim is `NoOverlap`: never two clients with time left on their own counts.

```commit
id: a
kind: choice
prompt: LeaseLock.cfg has two clients, Duration = 3, MaxDrift = 1 and Margin = 0. The server never grants while its own count is above zero. What does TLC report for NoOverlap?
choice: x | No violation. The server waits for the old lease to run out before it grants a new one. | misc=lease-is-exclusive
choice: y | A violation: a client whose clock missed a tick is still acting when the other client gets the lease. | correct
choice: z | Nothing useful: time goes on for ever, so TLC never finishes the search. | misc=time-needs-clock
feedback: x | The server's rule is right, by the server's clock. The client does not obey the server's clock; it obeys its own, and its own may be behind.
feedback: z | Every countdown in LeaseLock starts at Duration and stops at zero, and the drift counter stops at MaxDrift, so each variable takes only a few values. The model is small. The REASON section says why that was a choice.
```

```commit
id: b
kind: choice
prompt: LeaseLock.margin.cfg is the same model with Margin = 1: one tick of margin for at most one tick of drift. What does ./tla report?
choice: x | No violation, every action fires, and ActingAfterDrift is reached: a client acts after its clock lost a tick and still stops in time. | correct
choice: y | Still a violation. The margin has to be bigger than the drift, not equal to it. | misc=bound-off-by-one
choice: z | No violation, but ActingAfterDrift is not reached: with a margin, a client whose clock lost a tick never gets to act. | misc=margin-prevents-drift
feedback: y | Count it out. The client starts one tick short and loses at most one tick, so its count reaches zero no later than the server's. Equal is enough; the derivation is below.
feedback: z | The margin does not stop the drift. The clock still loses its tick while the client is acting. The margin only makes the client stop early enough anyway, and the witness shows TLC reached exactly that moment.
```

## LAB

:::lab trace-theater model=13-distributed-systems/specs/LeaseLock caption="What you're looking at: the trace in which two clients act at once. Watch serverLeft and clientLeft side by side, and find the step where they stop agreeing."
:::

Or in the terminal:

```sh
./tla check chapters/13-distributed-systems/specs/LeaseLock.cfg
```

:::expected 13-distributed-systems/specs/LeaseLock

:::reveal a
`NoOverlap` is violated, with a trace of {{fact 13-distributed-systems/specs/LeaseLock trace_states}} states. In the last state the second client has a fresh lease, and the first one still has time left on its own count. Somewhere during the first lease, one tick reached the server's clock and missed the client's. The server's count hit zero while the client still believed it had time.
:::

Then the same model with a margin:

```sh
./tla check chapters/13-distributed-systems/specs/LeaseLock.margin.cfg
```

:::expected 13-distributed-systems/specs/LeaseLock.margin

:::reveal b
No violation of `NoOverlap` in {{fact 13-distributed-systems/specs/LeaseLock.margin distinct}} distinct states. Every action fires, and the witness `ActingAfterDrift` is reached: a client really did act after its clock lost a tick, and still stopped before the server granted the lease again.
:::

## REASON

If you picked "no violation", you checked the server, and the server is fine. It never grants a lease while its own count is running. The trouble is that its count is not the one the client obeys.

:::fold Write something before opening: the server has a clock, and so does the client. Which clock decides when the client stops acting?
The client's. The client cannot ask the server "may I still act?" before every write; if it could, it would not need a lease. So a lease is a promise made in the server's time and kept in the client's time. Exclusivity needs the client's count to reach zero no later than the server's, whatever the clocks did in between.
:::

Now derive the margin instead of guessing it. Say the client's clock loses `d` ticks during a lease, with `d` at most `MaxDrift`. When the server's count reaches zero, `Duration` ticks of real time have passed since the grant, and the client has seen only `Duration - d` of them. It started at `Duration - Margin`, so its count stands at `(Duration - Margin) - (Duration - d)`, which is `d - Margin`. The client has stopped exactly when that is zero or less. The worst case is `d = MaxDrift`, so the rule is `Margin >= MaxDrift`. That is why the first model fails and the second passes: `Margin = 0` against `MaxDrift = 1`, then `Margin = 1` against the same drift.

:::math src=chapters/13-distributed-systems/specs/LeaseLock.tla
`NoOverlap` rests on an assumption that is not about the code at all: a client's clock loses at most `MaxDrift` ticks per lease. `SlowTick` is the only place the model says so, through its guard `drift < MaxDrift`. Change the world so that the guard is false (a clock that drifts more) and the derivation above no longer applies, whatever the server does.
:::

Look at what `SlowTick` stands for. A cheap clock that runs slow is one cause. A more common one is a client that stops running for a moment: a long garbage-collection pause, a virtual machine that was suspended, a laptop lid that was closed. A paused client sees no ticks at all, and when it wakes up its count says it still has time. To the protocol, a pause is drift.

:::fold Write something before opening: what if a pause can last any length of time? Which margin is enough then?
None. If the drift has no bound, `d - Margin` can be positive for any `Margin` you pick. A lease alone cannot keep a client that does not know it has stopped from acting. The fix moves the check to the resource being protected: every grant carries a number that grows, and the resource refuses a request whose number is older than one it has already seen. That is a fencing token. It is the same move as 13-03's terms, and 16-05 builds it.
:::

Next, the choice of countdowns. It was a choice. You could give the spec a variable `now` that starts at zero and grows by one each tick, and stamp each lease with an expiry time. That reads more like code. It is also a different model.

:::math src=chapters/13-distributed-systems/specs/LeaseLock.tla
A variable that grows by one on every tick takes infinitely many values along an infinite behavior, so a spec with such a `now` has infinitely many reachable states, and a breadth-first search of them never ends, unless you cut it off with a state constraint or abstract it with a `VIEW`. Both change what the check covers, and the countdown makes that choice explicit. A countdown that stops at zero takes the values `0..Duration` only. Two moments with the same counts left are the same state, which is right for this protocol: nothing in it can tell what time it is, only how much is left.
:::

That is the general trick for time in TLC: keep only the time that some decision depends on, measured relative to the event it depends on, and bounded. A timeout becomes "ticks left", a deadline becomes a countdown, and a clock that may be wrong becomes a second countdown that may lag.

:::tlc src=chapters/13-distributed-systems/specs/LeaseLock.margin.cfg
The witness `ActingAfterDrift` is what makes the pass worth reading. A model in which the drift can only happen while nobody holds a lease would also report no violation, and teach you nothing about the margin. Reaching a state where a client acts with its drift budget used up shows that TLC searched the case the margin exists for.
:::

:::did-not-show
The model has two clients, `Duration = 3`, `MaxDrift = 1`, and `Margin` of 0 or 1. Clocks may run slow, never fast. A grant reaches the client in the step that makes it, so message delay, which eats into the lease in the same way as drift, is missing. Nothing checks that a client ever gets the lease; that is the Mixed item. Real time is continuous; here it moves in whole ticks. The evidence table on the reference page lists what each kind of check covers.
:::

## IN YOUR EDITOR

The models are in `chapters/13-distributed-systems/specs/`. Check this lesson's exercises, and the two models above, with:

```sh
./tla check 13-04
```

When a lease trace fails, put the clocks side by side. Write each countdown in its own column and mark the step where they first disagree. That step is the assumption you made about time.

Then turn it on your own system. Name one timeout in it. What is it measured against, and what bounds the drift?

## PRACTICE

**Warm-up.** A lease in a world without time. `Tick` is a placeholder, and nothing ever runs out. Write it.

**Core.** Leases that can be renewed. Write `Renew` and the model the cfg's checks run on, and find out which shortcut TLC catches.

The Mixed item, `13-mx`, is on the mastery path: a lease server whose clocks are perfect, and a client that never gets a turn.

The AI item `13-ai2` is a renewable lease an assistant wrote, checked and described. Decide whether its claim is true and scoped to what was checked, starting with `./tla check 13-ai2`. Many of its mutants survive, and you will have to say why; the Core exercise has a guard that raises the same question.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 13-04, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "13-04 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 13-04-a
q: A lease client starts its count Margin ticks short, and its clock can lose up to MaxDrift ticks per lease. What must hold for two clients never to act at once, and why?
a: Margin >= MaxDrift. When the server's count reaches zero, a client that lost d ticks still has d - Margin left on its own count, so it has stopped exactly when Margin covers the worst drift.
```

```card
id: 13-04-b
q: Why does LeaseLock count time down to zero instead of keeping a variable now that grows on every tick?
a: A growing now takes infinitely many values, so the reachable states never run out. A countdown keeps only the time a decision depends on, relative to the grant, and bounded.
```
