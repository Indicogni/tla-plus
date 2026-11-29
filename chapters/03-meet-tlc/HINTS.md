<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 03 · Meet TLC

Three hints per exercise, review, AI item and gate. Open one at a time, and try again after each. Hint 3 is nearly the answer but never the whole formula. A gate passed with hint 3 open counts as "passed with help".

Each lesson also has "check your explanation": a good answer and a weak answer to its EXPLAIN IT prompts, with a line on why the weak one is weak. You grade your own notes; nobody else does.

### 03-01-ex1 hint 1

The error comes from TLC, not SANY: the module parsed fine. Read which constant TLC names, then look for where the cfg should have given it a value.

### 03-01-ex1 hint 2

`CONSTANTS` in the module declares names. `CONSTANTS` in the cfg assigns values. The cfg line has the form `CONSTANTS Name = value  Name = value`.

### 03-01-ex1 hint 3

Replace the `\* GAP` line with one `CONSTANTS` line that sets `Small` to the small jug's size and `Big` to the big jug's size, from the gap's comment.

### 03-01-ex2 hint 1

Find the line in `./tla`'s output that names an action. Then compare that action with its mirror image, `PourSmallIntoBig`.

### 03-01-ex2 hint 2

The action needs a guard (there is water to pour and room to receive it) and a new value for both jugs. The amount that moves is the smaller of what the big jug holds and the room left in the small one.

### 03-01-ex2 hint 3

Copy the structure of `PourSmallIntoBig` and swap the roles of the jugs everywhere: in the two guards, and in the amount that moves, which is a `Min` of what the source holds and the room left in the target.

### 03-02-ex1 hint 1

What would TLC need to find to refute "the big jug never holds 4 cups"? Write the claim so that exactly that state breaks it.

### 03-02-ex1 hint 2

`#` is read "is not equal to". The claim is about the big jug only, because the small jug cannot hold 4 cups.

### 03-02-ex1 hint 3

`NeverFour` has the same shape as `NeverFive`: one variable, one operator, one number. Replace the `TRUE` and delete its `\* GAP` marker.

### 03-02-ex2 hint 1

Ask what an unmarked jug lets you know. After a real pour, how do you know how much water is where?

### 03-02-ex2 hint 2

The claim is a disjunction: the small jug is at one of its two ends, or the big jug is at one of its two ends. `\in` is read "is an element of".

### 03-02-ex2 hint 3

Write `EmptyOrFull` as two disjuncts, one per jug, each saying the jug is at one of its two ends. Each disjunct uses `\in` and a set of two values, one of them a constant.

### 03-03-ex1 hint 1

The starter line names one action. Read its guard aloud: when is it true?

### 03-03-ex1 hint 2

A fill makes sense whenever the jug is not already full. Compare the guard with the guard of `FillSmall`.

### 03-03-ex1 hint 3

The comparison points the wrong way. The big jug can never hold more than `Big`, so `big > Big` is never true. Compare with `FillSmall`'s guard.

### 03-03-ex2 hint 1

Compare the distinct count with the run of the same jugs in 03-01. The model is missing most of its states. Which moves would create them?

### 03-03-ex2 hint 2

Evaluate `Poured(3, 1)` by hand: the small jug holds 3 cups and the big one has room for 1. A real pour moves 1 cup. What does the teammate's helper return?

### 03-03-ex2 hint 3

When the amount does not fit, a pour moves exactly as much as fits. One of `Poured`'s two parameters already says how much that is. Change only the `ELSE` branch.

### 03-04-ex1 hint 1

Write your predictions first. The gap itself is one line: the new sizes from the gap's comment.

### 03-04-ex1 hint 2

Look at what every move does to the amounts. Can a fill, an empty or a pour with a 4-cup and a 6-cup jug ever leave an odd number of cups in either jug? What does that say about 5, and about how many amounts each jug can hold?

### 03-04-ex1 hint 3

Replace the placeholder line with a `CONSTANTS` line setting `Small` to 4 and `Big` to 6, without the `\* GAP` marker. `NeverFive` should now pass, and the witness `BothFull` should be reached.

### 03-04-ex2 hint 1

`SpillOne` has a guard and changes one variable. Which one, and when is the move possible?

### 03-04-ex2 hint 2

Every action must say what happens to every variable. The small jug does not change.

### 03-04-ex2 hint 3

Three conjuncts: a guard on `big`, a new value for `big` written from its old value, and `UNCHANGED` for the other jug. Then predict: in which state does a spill first leave both jugs partly full?

### 03-05-ex1 hint 1

Read the last state of the deadlock trace, all of it. Is every value one the spec's actions know how to handle?

### 03-05-ex1 hint 2

`TypeOK` is a conjunction with one conjunct per variable. The heater's conjunct uses `\in` with a set of two strings.

### 03-05-ex1 hint 3

Once `TypeOK` is real, TLC stops at the state where a bad value first appears. Compare the string that action writes with the strings `TypeOK` allows, then read `Cool`'s guard to see why the room kept cooling afterwards.

### 03-05-ex2 hint 1

Start with the cfg. Which invariant does the module define for the requirement, and is it named in the cfg?

### 03-05-ex2 hint 2

Once `Comfortable` is checked, the trace ends one degree outside the band. Which action took it there, and what guard should have stopped it?

### 03-05-ex2 hint 3

In the cfg, add an `INVARIANT` line for the requirement. In `Cool`, one comparison lets the room take one step too many; make it stop at the bottom of the band. `Thermostat.grader.cfg` passes once the spec is right.

### 03-05-ex3 hint 1

Write `TypeOK` and `Init` first, and make every action body `FALSE` for now. The run then reports a deadlock in the initial state, which is expected until an action exists. Add one action at a time and run after each.

### 03-05-ex3 hint 2

Every action must give a value to all three variables, either directly or with `UNCHANGED`. `OpenDoor` changes two of them; `SetTimer` chooses its new value with `\in`.

### 03-05-ex3 hint 3

`DoorInterlock` relates two variables and says something only while the element is on. In `Tick`, the new value of `heating` can be written in terms of the new value of `timer`. The cfg needs the behavior spec, the constant, and an `INVARIANT` line for each invariant you wrote.

### 03-review hint 1

Run both cfgs and compare them. They differ by one line. What does that line stop TLC from reporting?

### 03-review hint 2

Read the deadlock trace to its last state. What should be able to happen next in a real ice maker, and which action in the module does that?

### 03-review hint 3

`Scoop` is defined but never used. "Every action in `Next` fires" says nothing about an action that is not in `Next`.

### 03-ai1 hint 1

Read the message one sentence at a time and mark each sentence as something TLC checked or something the assistant concluded.

### 03-ai1 hint 2

In the mutation report, look for a survivor whose description is a lift you would not ride in. Which property would have killed it?

### 03-ai1 hint 3

`DoorSafe` relates two variables, `moving` and `door`, and says nothing about a lift that stands still. Add it to the module and an `INVARIANT DoorSafe` line to the cfg; `MCLiftDoor.cfg` and `MCLiftDoor.states.cfg` then tell you whether it is too strict or too weak.

### 03-ai2 hint 1

Make three columns: what the message claims, what `./tla check` printed, and what is left over. Nothing should be left over.

### 03-ai2 hint 2

For each mutant `InBand` kills, the reading leaves the band. For each survivor, ask whether the reading can still leave the band in that mutant.

### 03-ai2 hint 3

Sort the survivors by what they change: an action removed, a `mode` guard dropped, a change to when heating starts. For each group, ask whether any behavior of that mutant can take the reading outside `Low..High`, and which other check covers what `InBand` cannot.

### 03-gate hint 1

Write `InsertCoin` and `Refund` first. Each changes only `credit`; the other three variables are `UNCHANGED`. Run your cfg after each.

### 03-gate hint 2

`Dispense` changes all four variables. Write its guard from the requirement's "when" sentence and its effect from the "drops one item and moves the credit" sentence. Write every new value in terms of the old, unprimed values: an action is an equation about two states, not a sequence of assignments.

### 03-gate hint 3

`Safety` relates two variables: the coins in the box and the number of items sold. Ask how many coins the box must hold after one sale, and after two.

### 03-gate-twin hint 1

Write `FeedCoin` and `Cancel` first. Each changes only `paid`; the other three variables are `UNCHANGED`. Run your cfg after each.

### 03-gate-twin hint 2

`PrintTicket` changes all four variables. Write its guard from the requirement's "when" sentence and its effect from the "prints one ticket and moves the payment" sentence. Write every new value in terms of the old, unprimed values: an action is an equation about two states, not a sequence of assignments.

### 03-gate-twin hint 3

`Safety` relates two variables: the coins in the cash box and the number of tickets printed. Ask how many coins the cash box must hold after one ticket, and after two.

### 03-01 check your explanation

**A good answer:** "My `PourBigIntoSmall` moves the smaller of what the big jug holds and the room left in the small one, so one jug always ends empty or full. It relies on the jugs having no markings; if you could pour by eye, the move would need a different amount. TLC checked `TypeOK` and `EmptyOrFull` in every reachable state of the model with a 3-cup and a 7-cup jug, plus coverage and the `FiveCups` witness; it checked nothing about other jug sizes."

**A weak answer:** "I copied the other pour and swapped the jugs, and TLC passed." It describes what was typed, not why the action is right, and says nothing about what the pass covers.

### 03-02 check your explanation

**A good answer:** "`EmptyOrFull` says one jug is always empty or full, which is true for real pours because a pour stops only at an empty source or a full target. The teammate's one-cup pour breaks it on the first pour that leaves water in both jugs, and TLC's shortest trace shows that within a few moves. If the jugs had markings, one-cup pours would be legitimate and the invariant would be the wrong requirement. TLC checked one model and stopped at the first violation; it did not explore the rest of the teammate's model."

**A weak answer:** "TLC found a counterexample, so the teammate is wrong." It does not say what the invariant means or why it matters, and "wrong" depends on the assumption about markings.

### 03-03 check your explanation

**A good answer:** "The helper returned 0 when the water did not all fit, so most pours moved nothing and the spec could never reach 5 cups; my fix returns the room left. Every action still fired in the broken version, and the witness `BothFull` needs only two fills, so neither coverage nor that weak witness could see it; only the failed break-it-on-purpose check (`NeverFive` passing) showed it. TLC checked one model with a 3-cup and a 7-cup jug, and a reached witness says one state is reachable, not that the pours are right in every state."

**A weak answer:** "The pour was broken and now it works." It names no evidence, does not say which check revealed the bug, and does not say what the fix assumes.

### 03-04 check your explanation

**A good answer:** "`SpillOne` takes a cup from the big jug whenever it has one. I predicted the trace would end at the first spill, but a spill cannot break `EmptyOrFull` while the small jug is empty or full; the first violation needs the small jug partly full as well, which is why the trace is longer. The counts describe one model, not the time it takes, and a spill is a modelling choice: real kitchens also spill from the small jug."

**A weak answer:** "TLC found more states and a violation." It repeats the output without explaining the trace's length or comparing with the prediction.

### 03-05 check your explanation

**A good answer:** "The cfg named only `TypeOK`, which a temperature below the band still satisfies, so the drift went unnoticed; naming `Comfortable` exposed it, and a strict guard on `Cool` fixed it. The fix assumes the controller reacts before the room cools further. TLC found no violation of `TypeOK` or `Comfortable` with `Target = 20` and `Band = 2`, with every action firing and the witness reached; it says nothing about real time, heat flow or a sensor that misreads."

**A weak answer:** "TLC now passes, so the thermostat is correct." It confuses a passing check with correctness and does not say which invariants or constants the pass covers.
