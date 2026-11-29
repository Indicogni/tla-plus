<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 09 · Eventually

Three hints per exercise, review, AI item and gate. Open one at a time, and try again after each. Hint 3 is nearly the answer but never the whole formula. A gate passed with hint 3 open counts as "passed with help".

Each lesson also has "check your explanation": a good answer and a weak answer to its EXPLAIN IT prompts, with a line on why the weak one is weak. You grade your own notes; nobody else does.

### 09-01-ex1 hint 1

The loop goes back to the all-red state with the turn still at north-south. Which variable decides who goes green next, and which action should change it?

### 09-01-ex1 hint 2

`Stop(d)` is the only action that runs when a direction gives up the crossing. Right now it leaves `turn` where it was.

### 09-01-ex1 hint 3

The placeholder line is about `turn'`. Which direction should be allowed to go green next, and is there an operator in the module that names it?

### 09-01-ex2 hint 1

Ask of each formula: if it were broken, could you point at one state? "An answer nobody asked for" is visible in a single state, as a relation between the two counts. So is "a question still open when the next one is asked": a state with too many questions waiting. "Every question gets an answer" is not visible in any one state, which is why it is written for you and checked under `PROPERTY`, in `HelpDesk.live.cfg`.

### 09-01-ex2 hint 2

Both of your formulas compare `answered` with `asked`. The safety half says which count may never be ahead. The deadline says how far behind the answers may fall: when the customer asks question `k + 1`, question `k` already has its answer.

### 09-01-ex2 hint 3

Safety: one comparison between the two variables, the right way round. Deadline: a bound on `asked - answered`. If the echo desk passes, your safety half allows a second answer to one question. If `HelpDesk.deadline.cfg` passes, your bound lets two questions wait at once. If `MCHelpDesk.impatient.cfg` passes, your deadline covers only one question, the first or the last. If the silent desk reports an invariant instead of the liveness half, one of your formulas forbids a state in which one question is waiting, which the deadline allows.

### 09-02-ex1 hint 1

Find north in the lasso. Is it in the stem, the loop, or both? In how many states of the loop?

### 09-02-ex1 hint 2

The table in lesson 09-02 has one row for "again and again" and one for "from some point on, always". The starter uses the second.

### 09-02-ex1 hint 3

Swap the two operators in front of the state predicate. If the jammed beam passes, you have a formula that is true once, not again and again. If the dark lighthouse passes, you changed the predicate.

### 09-02-ex2 hint 1

Draw the real program as a lasso. Its loop has a single state. Then draw the re-drying program: its loop has two states, and only one of them is "done". Then the rinsing program: it washes twice. Which wash has a "dry" after it?

### 09-02-ex2 hint 2

"Comes to rest in done, for good" is "from some point on, always done". "Whenever washing, later drying" is the shape `P ~> Q`.

### 09-02-ex2 hint 3

`Finishes` puts two operators in front of `stage = "done"`; which order is "eventually always"? `WashLeadsToDry` relates `stage = "wash"` and `stage = "dry"` with the leads-to operator.

### 09-03-ex1 hint 1

TLC says `ToastPops` "is not a state predicate". Look at how `ToastPops` is defined. Which operator in it is not about a single state?

### 09-03-ex1 hint 2

An invariant is evaluated in one state at a time. A leads-to is about what comes later in a behavior. The liveness cfg already checks `ToastPops` the right way.

### 09-03-ex1 hint 3

`Toaster.live.cfg` already checks `ToastPops` with the keyword that judges whole behaviors. What is left for the safety cfg to do with it?

### 09-03-ex2 hint 1

In the first state of every behavior, the door is closed and `pressed` is `FALSE`. What does `FALSE => anything` evaluate to?

### 09-03-ex2 hint 2

The teammate's formula is about the first state because nothing stands in front of the `=>`. The requirement is about every state in which the remote has been pressed.

### 09-03-ex2 hint 3

The teammate's implication is right about one state; the requirement wants it about every state. 09-02's table has an operator that says exactly that. The door's goal state is "open", not merely moving: the jammed door must fail, and the idle door, where nobody has to press, must pass.

### 09-04-ex1 hint 1

In the trace's last state the kettle is on and not yet boiling. Which action is enabled there? Why does the spec allow it not to happen?

### 09-04-ex1 hint 2

`Spec` is `Init /\ [][Next]_vars` and nothing else. Lesson 09-04 added one conjunct to the buffer's spec to rule out stopping while a real step is possible.

### 09-04-ex1 hint 3

`FairSpec` in `BoundedBuffer.tla` has the conjunct you need. Which part of it names the variables, and does that part match the subscript of your box?

### 09-04-ex2 hint 1

Write the property first and run it: the courier with no assumption stops for good with a parcel undelivered. That stop is what the assumption must rule out.

### 09-04-ex2 hint 2

"Every parcel is delivered" quantifies over `Parcels` and says, of each one, that it is delivered at some point. The assumption is the one from lesson 09-04.

### 09-04-ex2 hint 3

`EveryParcelDelivered` needs a quantifier over parcels and one temporal operator from 09-02's table. If the careless courier passes, your formula is about some parcel, or about loading. `Spec` gets the same extra conjunct as `FairSpec` in `BoundedBuffer`.

### 09-05-ex1 hint 1

Read the last state of `PrintJob.cfg`'s trace. Is the job done there? Then read what the two `MCPrintJob` cfgs check, and why each must still deadlock.

### 09-05-ex1 hint 2

`Finished` changes nothing, so it is `UNCHANGED vars` plus a condition. The condition is the difference between a finished printer and a jammed one, and one of the jammed printers stops with its head idle.

### 09-05-ex1 hint 3

The guard has to be true only when the whole job is out, and the module already defines a predicate that says so. A guard of "nothing else can happen" is `CHECK_DEADLOCK FALSE` again: it lets any stuck printer rest.

### 09-05-ex2 hint 1

After you write the property, read the trace's end. A loop of `Send` and `Lose` is the network winning every time. Could any client do better against that network?

### 09-05-ex2 hint 2

The requirement can only hold if the network does not lose every copy for ever. In this model the assumption is a counter: `Lose` may fire while `losses` is below `MaxLosses`, and each loss adds one. A counter with a fixed bound is a stronger assumption than "the network loses only finitely many copies", but it is the simplest one to write in a finite model. Chapter 10 states the weaker one.

### 09-05-ex2 hint 3

`EventuallyDelivered` needs one operator from 09-02's table. In `Lose`, the `TRUE` becomes a guard that mentions `MaxLosses`, and the `UNCHANGED` line becomes one line for `losses` and one for `delivered`. If `MCCountedLink.cfg` does not reach `LostEverything`, your guard ignores `MaxLosses`; if it reports `LossesCounted` violated, a loss does not add exactly one.

### 09-05-ex3 hint 1

Start with `TypeOK`, `Init` and `Tick`, and a cfg with `SPECIFICATION Spec`, the constants and `INVARIANT TypeOK`. Run it before you write anything else.

### 09-05-ex3 hint 2

`Hold` changes two variables: it sets the hold flag and counts the hold. `Finished` rests only after ignition. `Spec` needs the assumption from lesson 09-04, and `EventuallyLaunched` also needs the bound on holds to be true.

### 09-05-ex3 hint 3

`NoEarlyLaunch` is an implication from `launched` to a fact about `count`. `EventuallyLaunched` needs one operator from 09-02's table, and it is about the launch, not the clock. The safety cfg names `TypeOK` and `NoEarlyLaunch`; the liveness cfg names the temporal property after `PROPERTY`.

### 09-mx hint 1

Read the trace in order. Both clerks read before either writes. What does each write back? The default trace shows only the variables that change; `./tla trace --full` shows the tally and both notes in every state.

### 09-mx hint 2

This is the lost update from chapter 06. Reading and writing must happen without the other clerk in between, and the module already has a variable for that.

### 09-mx hint 3

In `Read`, wait until the lock is free and take it; in `Write`, give it back. Each gap replaces the `UNCHANGED lock` line with a guard and a new value, or with a new value alone.

### 09-review hint 1

The liveness trace ends with stuttering. In that last state, is any real step possible? If not, why did the safety cfg, with deadlock checking on, not report it?

### 09-review hint 2

Look at `Finished`. In which states is it a `Next` step? What does TLC's deadlock check ask about each state?

### 09-review hint 3

There are two problems, one hiding the other. One is the order in which each job takes the disk and the network. The other is the missing guard on `Finished`. If `MCBackup.jam.cfg` says the flaw is still there, you fixed only the first. TLA+ needs an operator defined before it is used: if your guard uses `BothDone`, move its definition above `Finished`, or write the condition inline.

### 09-ai1 hint 1

List the lines of `Dispatcher.cfg`. Which of them is about something eventually happening?

### 09-ai1 hint 2

"Every open ticket is eventually assigned" is about each ticket: whenever it is open, it is assigned later. Then ask what the assistant's `Spec` allows the dispatcher to do while a ticket waits.

### 09-ai1 hint 3

It needs a quantifier over tickets and one operator from 09-02's table, between two values of `status[t]`. If `MCDispatcher.stall.cfg` passes, one ticket is enough to satisfy it; if `MCDispatcher.late.cfg` fails, it asks for more than assignment. The trace on the AI's own `Spec` ends in a stutter: lesson 09-04 says what that means.

### 09-gate hint 1

Write `TypeOK`, `Init`, `Call` and `Close` first, with the cfg, and run it after each. Then `Open`, then the three movements. Write `Liveness` before you add the assumption to `Spec`, and watch it fail.

### 09-gate hint 2

`Up` and `Down` each need four conditions: the direction, a closed hatch, no call at the car's own floor, and a waiting floor ahead. `Turn` needs waiting floors, none at the car's floor, and none ahead in the current direction.

### 09-gate hint 3

`Safety` relates `hatch` and `car`. `Liveness` is about every floor, and about `calls` and `hatch`; lesson 09-02's table has the operator for "whenever this, later that". `Spec` gets the assumption from lesson 09-04.

### 09-gate-twin hint 1

Write `TypeOK`, `Init`, `TakeTicket` and `ShutWindow` first, with the cfg, and run it after each. Then `OpenWindow`, then the three movements. Write `Liveness` before you add the assumption to `Spec`, and watch it fail.

### 09-gate-twin hint 2

`StepRight` and `StepLeft` each need four conditions: the heading, a shut window, no ticket at the clerk's own station, and a waiting station ahead. `TurnAround` needs waiting stations, none at the clerk's station, and none ahead.

### 09-gate-twin hint 3

`Safety` relates `window` and `clerk`. `Liveness` is about every station, and about `tickets` and `window`; lesson 09-02's table has the operator for "whenever this, later that". `Spec` gets the assumption from lesson 09-04.

### 09-01 check your explanation

**A good answer:** "`NoAnswerUnasked` says answers never outnumber questions; it is safety, because a desk that breaks it does so in one visible state, as the echo desk does with its second answer. `AnsweredBeforeNext` is safety too: the deadline makes a violation finite, two questions waiting at once, and TLC shows the real desk reaching that state in a short trace. `EveryQuestionAnswered` is liveness, because no finite stretch can show that an answer will never come. The two requirements are different, not stronger and weaker: the real desk meets the manager's and misses the deadline, and the silent desk meets the deadline, because its customer never asks again, and leaves the question unanswered for good. Only the liveness half depends on the fairness conjunct in `Spec`. TLC checked desks of two and three questions; it says nothing about how long anyone waits in time."

**A weak answer:** "I wrote the two formulas and all six cfgs met their goals." It does not say which formula is which kind, why, or what the silent desk shows about a deadline counted in questions.

### 09-02 check your explanation

**A good answer:** "`Finishes` is `<>[]` on 'done', because the program's loop is a single 'done' state and the requirement is that it stays there; the re-drying program's loop alternates "dry" and "done", so it fails, where `[]<>` would wrongly pass. `WashLeadsToDry` is a leads-to, which fails on the program that never dries and on the one that washes a second time without drying, where "some wash is followed by a dry" would wrongly pass. Both depend on the fairness in `Spec`, which forbids the program stopping half-way. TLC checked one five-stage program; the model has no time, so 'later' has no deadline."

**A weak answer:** "I used <>[] and ~> and it passed." It names the operators without saying why each fits its requirement, or what the re-drying program shows.

### 09-03 check your explanation

**A good answer:** "The teammate's `pressed => <>(door = "open")` is a claim about the first state, where nothing is pressed, so it held for every door, including the jammed one, and TLC did not warn. `pressed ~> (door = "open")` is the same claim made about every state; it passes on the real door and on the idle one, and fails on both broken ones. It relies on the fairness assumption in `Spec`. TLC checked one door with no time and no safety beam."

**A weak answer:** "The formula was wrong, so I fixed it." It does not say what the wrong formula actually claimed, or why TLC gave no warning.

### 09-04 check your explanation

**A good answer:** "`EveryParcelDelivered` says each parcel is delivered at some point. Without an assumption, TLC refuted it with a courier that stops for ever with a parcel in the van, because stopping is always legal. `WF_vars(Next)` assumes a courier with work left keeps working; with it the property holds for two parcels. If couriers can take the van home with parcels inside, the assumption is false and the pass means nothing about them."

**A weak answer:** "I added fairness and the property passed." It does not say what the fairness assumes about the courier, or what TLC showed without it.

### 09-05 check your explanation

**A good answer:** "With no bound on losses, the counterexample is a loop of sending and losing: no deadlock, no progress. That is not a client bug but a network that never lets anything through, so the requirement needs an assumption, which I wrote as a counter: the network loses at most `MaxLosses` copies. With it and the fairness in `Spec`, the request gets through, with every action firing and the witness reached. A real network that loses more often than that is outside what was checked."

**A weak answer:** "I bounded the losses so the check passes." It treats the bound as a trick to make TLC quiet, not as an assumption about the network that someone has to be able to defend.
