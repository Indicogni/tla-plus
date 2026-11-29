<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
<!-- lint-allow: number reason=the chapter number in the title, not a count -->
# Concepts: 01 · States, steps, behaviors

A recap of each lesson in plain words, for when you come back later. It is not a replacement for the lessons: they have the predictions, the builder tasks and the derivations. Counts quoted here come from TLC, run on the TLA+ copies in `specs/`.

## 01-01 · A state is a snapshot

**The idea.** A *state* is a value for every variable of a model, all at the same instant. Not the variables you happen to care about: every one. Two snapshots are the same state exactly when every variable has the same value in both, so changing one variable by the smallest amount gives a different state.

Which variables a model has is your decision, and it is the first act of abstraction. Things that never change, like the dial lock's code, are part of the rules rather than the state. Things that do not matter for your question, like the colour of the lock, are left out. A variable you forget makes different situations look identical; a variable you add without need multiplies the number of states.

Programs hide one variable that is easy to forget: the *program counter*, where in the code the program is. A program at two different lines with the same data is in two different states, because what can happen next differs. There is nothing special about a program counter. It is one more variable, and a model includes it only when "where we are in a procedure" matters.

A condition such as "the lock is open" is not a state. It is true of many states: every one with the shackle up, whatever the wheels show. The event of opening is not a state either. It is a change between two states, which 01-02 calls a step.

**A worked example (not from the lessons).** A desk lamp has a switch (on or off) and a dimmer with three settings. A state needs both values, so there are three dimmer settings for each switch position: six states. "The lamp is lit" is a condition, true of the three states with the switch on. If the dimmer cannot turn while the lamp is off, and the switch turns off only at the lowest setting, then "off at medium" and "off at high" can never happen, which is the next lesson's subject.

**Real mistakes.**

- *Counting the interesting variables only.* The dial lock has twice as many states as wheel settings, because the shackle doubles them. `./tla check 01-01` agrees for the ten-digit lock: `model check: no violation found in 2000 distinct states (7002 generated, depth 32)`. The same mistake on a lock with a code button leaves out the code, which becomes a variable the moment it can change.
- *Calling a condition a state.* "Open", "busy" and "logged in" are usually true of many states.
- *Forgetting the program counter.* Two moments with the same data but different next moves are different states.

**Read more.** States as assignments of values to variables, and behaviors as sequences of them, are introduced in [*Specifying Systems*, chapter 2, "Specifying a Simple Clock"](https://lamport.azurewebsites.net/tla/book.html) (the book is free to download from that page).

## 01-02 · Steps and the state graph

**The idea.** A *step* is a pair of states: the one before and the one after. An *action* is a rule that says which steps are allowed, usually as a condition on the before-state and a description of what changes. One action allows many steps: TurnA in the tiny lock allows a step out of every state where the shackle is closed.

A state is *reachable* when some sequence of allowed steps leads to it from an initial state. The *state graph* is the reachable states together with the steps between them. Many perfectly good snapshots are unreachable: the tiny lock can never be open with its wheels at `0-0`, because the shackle opens only at the code and the wheels then jam. So the number of reachable states can be far smaller than the number of combinations of values.

You build the graph by *breadth-first search*: start with the initial states, try every action in every state, add each new state once, and repeat until nothing new appears. TLC does exactly this. Its *distinct states* count is the number of boxes in the graph, and its *depth* is the number of rows when each state sits on the row of its shortest distance from the start, counted in states. A path always takes one step fewer than the states it visits.

A state with several arrows out is a place where the system does not decide what happens next. That is *nondeterminism*, and chapter 02 shows how a spec says "either of these may happen".

**A worked example.** A door has a latch (open or shut) and a bolt (in or out). The bolt can go out only while the door is shut, and the door can open only while the bolt is in. Of the four combinations, "open with the bolt out" is unreachable from "shut, bolt in": opening needs the bolt in, and the bolt cannot move while the door is open.

**Real mistakes.**

- *Multiplying the domains.* For the tiny lock, two times two times two is the number of snapshots, not the number of reachable states. `./tla check 01-02` reports `model check: no violation found in 5 distinct states (11 generated, depth 3)`: fewer, because the open snapshots away from the code cannot happen.
- *Treating an action as one arrow.* An action is a rule; it appears as an arrow out of every state where its condition holds.
- *Counting arrows or routes as states.* A state reached by two routes is still one state.

**Read more.** How TLC computes the reachable states, one level at a time, is described in [*Specifying Systems*, chapter 14, "The TLC Model Checker"](https://lamport.azurewebsites.net/tla/book.html).

## 01-03 · Behaviors are infinite

**The idea.** A *behavior* is an infinite sequence of states. A spec picks out some of them, the behaviors of its system: the ones that start right and in which each consecutive pair is a step the spec allows. Every behavior is infinite, including the behaviors of systems that stop. A system that stops is modelled by a behavior that reaches its final state and then repeats it forever. Each repetition is a *stuttering step*: a step that changes none of the spec's variables. With every behavior infinite, "always" and "eventually" never need a special case for the end.

Stuttering steps are allowed anywhere, not only at the end, so a behavior may also repeat a state in the middle. Chapter 04 explains why that is useful.

The state graph is not the set of behaviors. A graph with a handful of states has infinitely many behaviors: stuttering alone gives that, and the print job's jam loop adds histories that never finish, since the job can jam any number of times before it finishes, or jam forever. A behavior is an endless walk across the graph, following an arrow or staying put at each step. A *lasso* writes such a walk down in finite space: a finite stem, then a finite loop repeated forever (an eventually periodic behavior). Not every behavior is a lasso, because a walk can vary forever without repeating a pattern, but lassos are the shape TLC uses when it shows you an infinite behavior.

TLC reports a reachable state where no action is allowed, so that only stuttering steps remain, as a *deadlock*. For the print job, that state is done, and the report is TLC's warning, not a statement about the logic: in the logic, the behavior stutters at done forever.

**A worked example.** A kitchen timer counts down three, two, one, zero, and then rings. Its behavior that takes a step whenever it can is three, two, one, zero, zero, zero, and zero forever: a lasso whose stem counts down and whose loop is zero stuttering in place.

**Real mistakes.**

- *Ending a behavior at the last state.* A behavior always has a next state; for a finished system it is the same state.
- *Counting behaviors from the graph.* The print job's graph has one state per status and infinitely many behaviors.
- *Reading a deadlock report as a contradiction.* For the print job, TLC's raw log says `Deadlock reached.` and `./tla` sums it up as `model check: deadlock reached; trace has 3 states (2 steps); 4 distinct states`, with a trace that ends at done. The job was meant to stop there.

**Read more.** Behaviors, stuttering steps, and why a clock's spec allows them are in [*Specifying Systems*, chapter 2, "Specifying a Simple Clock"](https://lamport.azurewebsites.net/tla/book.html).

## 01-04 · A spec is a filter

**The idea.** Picture every infinite sequence of states you could write down for a system, sensible or absurd. A *spec* is a filter on all of them: it allows some behaviors and rules out the rest. For the specs in this course the filter has two meshes. The first state must be one of the initial states, and every step must be allowed by one of the actions or change nothing. A behavior that passes both is a behavior of the system.

A spec allows only the steps its actions describe. It does not need to forbid anything else. A step that makes the right change at the wrong moment (Go while the walk signal is on) fails the second mesh just as surely as a change no action describes (yellow straight to green).

Properties you never wrote down can follow from the conditions you did write. The traffic light never shows green while walk is on, because Walk happens only on red and Go only once walk is off. Both conditions are needed: delete either one and the filter lets the dangerous behaviors through, which is what many spec bugs look like: a hole in the filter, not a wrong action.

An action allows a step; it never requires one. Because steps that change nothing are always allowed, a filter on steps also allows a system that stops doing anything at all. Saying that something must eventually happen needs more than a list of allowed steps, which is the subject of chapters 09 and 10.

**A worked example.** An elevator door's table says "Open is allowed when the car is stopped". The behavior "stopped and shut, stopped and open, moving and open" breaks the second mesh at its last step if no action lets the car move while the door is open, whether or not anyone wrote "never move with the door open".

**Real mistakes.**

- *Checking what an action changes but not when it may fire.* That is the condition, and it is half of every action.
- *Forgetting the first state.* A behavior with perfect steps from the wrong start is not allowed.
- *Building only half an action.* Leave out Stop and the half-built light freezes on yellow; `./tla` reports `model check: deadlock reached; trace has 3 states (2 steps); 3 distinct states`, ending at yellow.
- *Reading "allowed" as "required".* The traffic light allows behaviors in which nobody ever crosses.
- *Reading a pass as safety.* The careless light, which lets cars go while walk is on, passes `./tla check 01-04` with `no violation found`, because the run checks only `TypeOK`. A pass answers the question you asked, and nobody asked about crossings.

**Read more.** A spec as a formula over behaviors, with an initial condition and a next-state relation, is set out in [*Specifying Systems*, chapter 2, "Specifying a Simple Clock"](https://lamport.azurewebsites.net/tla/book.html).
