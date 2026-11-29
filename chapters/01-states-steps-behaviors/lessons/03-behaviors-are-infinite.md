---
id: 01-03
title: Behaviors are infinite
minutes: 40
track: essentials
lab: state-graph
lab_model: PrintJob
recall: [01-02-a, 01-02-b, 01-01-a]
skills: [abstraction]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Two cards from 01-02 (steps versus actions, and why fewer states are reachable than exist) and one from 01-01 (what a state is). States and steps are the alphabet. Today you write the words.

## COMMIT

One print job on an office printer that jams. The job waits in the queue, then prints. Printing ends in one of two ways: the job finishes, or the paper jams. When it jams, someone pulls out the crumpled sheet and the job goes back in the queue. Once the job is done, nothing more can happen to it.

| Action | Allowed when the job is | It becomes |
|---|---|---|
| Start | queued | printing |
| Finish | printing | done |
| Jam | printing | jammed |
| Clear | jammed | queued |

A *behavior* is a sequence of states: a first state, a second, a third, and so on. A behavior *of the job* starts queued, and each of its changes is allowed by the table.

```commit
id: a
kind: choice
prompt: The job starts queued. How many different behaviors does it have?
choice: w | Finitely many: one for each route through the table that never repeats a state. | misc=behaviors-finite
choice: x | Two: either it finishes, or it jams. | misc=graph-is-behaviors
choice: y | A large but finite number: every route through the table that ends at done. | misc=behaviors-finite
choice: z | Infinitely many. | correct
feedback: w | Nothing stops a behavior from repeating a state. Jam, Clear and Start bring the job back to queued, and it can go round as often as it likes.
feedback: x | Those are the two things that can happen after printing starts. But a jam sends the job back to the queue, and then the choice comes round again. Jam once and finish, jam twice and finish: different histories.
feedback: y | Every route to done does give a behavior, once the job stays at done. But those routes are already infinitely many: jam once, twice, three times, then finish. And nothing makes the job reach done at all: jam, clear, start, jam, clear, start.
feedback: z | Right. The job can jam any number of times before it finishes, or jam forever.
```

```commit
id: b
kind: choice
prompt: In some behavior, the job reaches done. What is the next state of that behavior?
choice: x | There is none. The behavior ends at done. | misc=behaviors-finite
choice: y | Done again, and again after that, forever. | correct
choice: z | There is none, and since nothing is allowed, this history is not a behavior of the job at all. | misc=behaviors-finite
feedback: x | That is how a log looks: it stops when the program stops. A behavior is not a log. Read the reveal for why the course insists on a next state.
feedback: z | It is the history of a job that finished, which is exactly what we want to allow. The trouble is only the word "ends". The reveal fixes it.
feedback: y | Right. A system that stops is a system whose state stops changing.
```

## LAB

:::lab state-graph model=PrintJob caption="What you're looking at: every state one print job can reach and every step between them. The job starts queued. No arrow leaves done."
:::

1. Find a loop: a route that leaves a box and comes back to it. Which actions does it use?
2. Use the builder to show a path from the start to done. Then, on paper, write a different route to done that is longer.
3. Look at done. No arrow leaves it. Before you read on, say what you think the job's history does after it gets there.

:::reveal a
Infinitely many, from a graph of only {{fact 01-states-steps-behaviors/specs/PrintJob distinct}} states. The job can finish without a jam, or after one jam, or after two, and each of those is a different behavior. It can also jam, be cleared, start, and jam again, round and round the loop, without ever finishing. Nothing in the table forbids that. A finite graph, infinitely many histories.
:::

:::reveal b
Done, then done, then done, forever. Every behavior is an infinite sequence of states. When nothing more happens to the job, its history does not stop; its state stops changing. Each step from done to done is a step that changes nothing. Such a step has a name: a *stuttering step*.
:::

## REASON

If you picked "the behavior ends at done", you described a run the way a log file shows it: the log stops when the program stops. That is a fine way to look at programs. It is not how the course looks at systems, and chapters 09 and 10 are built on the difference.

**A behavior is an infinite sequence of states.** Each consecutive pair is a step. A spec picks out the behaviors of its system: the ones that start right and take only steps it allows. So what do we do with a system that finishes? We say that after its last real change, it stays where it is, forever.

Think of a security camera pointed at an empty room. The recording does not end when the last person leaves. Frames keep coming, and every frame shows the same empty room. Nothing happens, and the camera faithfully records nothing happening. A finished print job is that room.

:::fold Write something before opening: why go to the trouble? Why not let some behaviors be finite?
Because then every idea would need two versions. Some systems never stop: a traffic light, a web server, a heartbeat. Others stop: a print job, a database migration, a program. If behaviors could be finite, every claim about "always" or "eventually" would need a special case for the end. With every behavior infinite, there is no end to worry about. Stopping is one ordinary way to go on forever.
:::

:::math src=chapters/01-states-steps-behaviors/specs/PrintJob.tla
In TLA+, a behavior is an infinite sequence of states, and every spec of the shape this course uses allows *stuttering steps*: steps that leave all of its variables unchanged. A terminating system is modelled by a behavior that reaches its final state and then stutters forever.
:::

There is a consequence you may not expect. Nothing about this is special to done: the course's specs allow a step that changes nothing from every state. So queued, queued, printing, done, done, … is also a behavior of the print job: the snapshot was taken twice before anything changed. That looks like a waste now. It is what lets a detailed spec *implement* a simpler one, matching it step for step once you allow for steps that change nothing. Chapter 04 starts that idea and chapter 11 finishes it.

Now go back to the first question. The graph has {{fact 01-states-steps-behaviors/specs/PrintJob distinct}} states and a handful of arrows. The behaviors are infinitely many: stuttering alone gives that (wait in the queue for one step, or two, or a thousand, before printing), and the jam loop adds histories that never finish. **The state graph is not the set of behaviors.** The graph is a map. A behavior is one journey across it that never stops: at each step it follows an arrow or stays where it is.

:::fold Write something before opening: an infinite journey on a map with only a few places must do something over and over. What?
It must visit some state again and again: with only a few places to be and infinitely many steps to take, some place comes up infinitely often. A behavior that finishes sits at done forever. One that never finishes either goes round the jam loop forever, or stops in queued, printing or jammed and stutters there forever. The spec allows that too, because nothing in it forces a step.
:::

That shape has a name. A *lasso* is a behavior written as a stem followed by a loop that repeats forever. "Queued, printing, done, then done forever" is a lasso: the stem is queued and printing, the loop is done stuttering in place. "Queued, printing, jammed, then back to queued, forever" is a lasso whose loop is the whole circle. "Queued, printing, then printing forever" is a lasso too, of a job stuck on the printer.

:::fold Write something before opening: is every behavior of every system a lasso?
No, not even for the print job. Go round the jam loop forever, but stutter at queued once on the first trip, twice on the second, three times on the third, and so on. That behavior is allowed, and no stretch of it repeats forever, so it has no stem-and-loop description. Lassos are the *eventually periodic* behaviors: a finite stem, then a finite loop repeated forever. TLC can print one as a finite trace, and chapter 09 shows you how it does.
:::

:::math src=chapters/01-states-steps-behaviors/specs/PrintJob.tla
A finite state graph allows infinitely many behaviors, so the graph is not the set of behaviors. A *lasso* is a behavior made of a finite stem followed by a finite loop repeated forever. Every lasso can be written down in finite space. Not every behavior is a lasso: a behavior may vary forever without settling into one repeating loop.
:::

TLC itself treats done in its own way. Ask it to check the print job with its default settings, and it complains:

:::tlc src=chapters/01-states-steps-behaviors/specs/PrintJob.deadlock.cfg
TLC reports a *deadlock*: a reachable state where no action is allowed, so the only step the spec allows from it is a stuttering step. Here it is done.

{{output 01-states-steps-behaviors/specs/PrintJob.deadlock}}

In the logic, nothing is wrong: the behavior stutters at done forever. TLC flags such a state because a system that can no longer act is often a bug, such as a job stuck in the queue with nothing able to start it. Chapter 06 separates the two cases. `PrintJob.cfg`, which checks the twin of the lab's model, turns this report off, with a comment saying why.
:::

:::did-not-show
The graph and TLC covered one job on one printer. They said nothing about several jobs competing for the printer, about pages, or about how long a jam takes to clear. Nothing here says a jammed job will ever be cleared, or that a queued job will ever start. The table allows those steps; it does not promise them. Chapters 09 and 10 are about that difference.
:::

## IN YOUR EDITOR

The TLA+ copy of the job is `chapters/01-states-steps-behaviors/specs/PrintJob.tla`, with two configurations: `PrintJob.cfg` checks every state with the deadlock report turned off, and `PrintJob.deadlock.cfg` leaves it on. Run:

```sh
./tla check 01-03
```

The block for `PrintJob.cfg` reads:

{{output 01-states-steps-behaviors/specs/PrintJob}}

The deadlock block is the one quoted above. The block for `CancellablePrintJob` contains the Core's answers, so do the Core first. Notice that the deadlock report's trace has its states numbered from one, ending at done. It shows how TLC got there. It is not the whole behavior: that goes on, at done, forever.

## PRACTICE

**Warm-up: a worked example, then your turn.** Here is the behavior "jams once, then finishes", written in full: queued, printing, jammed, queued, printing, done, done, done, and done forever.

Now write the behavior "jams every time and never finishes" as a lasso: a stem, then a loop.

:::fold Write something before opening: the stem and the loop.
The stem is empty: the job starts in the loop. The loop is queued, printing, jammed, and then back to queued, forever. If you wrote the stem as "queued" and the loop as "printing, jammed, queued", that describes the same behavior. A behavior can have several lasso descriptions.
:::

**Core.** Give the printer a Cancel button. In the builder, add `"cancelled"` to the values of `status`, and add an action Cancel that is allowed when the job is queued or jammed (`status = "queued" \/ status = "jammed"`, where `\/` is read "or") and sets the status to `"cancelled"`. Before you look, answer four questions. How many states? How many arrows? Which states have no arrow out? Can a job still jam forever? Then open the fold to compare.

:::fold Write something before opening: your four answers.
TLC's copy of the changed job reached {{fact 01-states-steps-behaviors/specs/CancellablePrintJob distinct}} distinct states, with {{fact 01-states-steps-behaviors/specs/CancellablePrintJob generated}} generated. As 01-02 showed, "generated" is the start plus one for each arrow TLC followed, so the graph has one arrow fewer than that number. Count yours: Start out of queued, Finish and Jam out of printing, Clear out of jammed, and Cancel out of both queued and jammed. Neither number tells you whether Cancel's condition is right: a Cancel allowed from queued or printing gives the same two. Check which arrows Cancel adds: one out of queued, one out of jammed. The one new state is cancelled. Done and cancelled now have no arrow out, and every behavior that reaches either one stutters there forever. And yes, a job can still jam forever. Cancel is allowed while the job is jammed; nothing makes anyone press it. A table of allowed steps says what *may* happen, never what *must*.
:::

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 01-03. Compare your answers with "01-03 check your explanation" in `HINTS.md`.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

For the first prompt, explain in your own words why the print job has infinitely many behaviors but only a few states.

## CARDS

```card
id: 01-03-a
q: A print job reaches done, and nothing more can happen to it. What is the next state of its behavior?
a: Done again, and again forever. Every behavior is infinite, so a system that stops still has a next state: the same one. The step from done to done changes nothing and is called a stuttering step.
```

```card
id: 01-03-b
q: Why does TLA+ make every behavior infinite, even for a system that finishes?
a: So that there is one shape for everything. Stopping is a final state repeated forever, and claims about "always" and "eventually" need no special case for the end.
```
