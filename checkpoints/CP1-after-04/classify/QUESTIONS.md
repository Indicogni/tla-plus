<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP1 classify · Ten quick calls

**Time:** about 15 minutes. No tools: answer from what you know, then mark yourself against `solutions/checkpoints/CP1-after-04/classify/ANSWERS.md`.

For each item, write your answer and one line of reason. A reason that would convince a teammate counts; a lucky guess does not. The items are in no particular order, and nothing tells you which chapter each comes from. That is the point.

**1.** A lift has variables `floor` and `doors`. Consider:

```text
floor' = floor + 1 /\ UNCHANGED doors
```

Is this a state predicate, an action, or a temporal formula? Could you put its name on an `INVARIANT` line of a cfg?

**2.** In a spec of two bank transfers, both transfers finish, and from then on no action of `Next` is enabled. Is that behavior finite or infinite? What comes after the last state in which a variable changes?

**3.** The same lift, and the rule that it moves only with its doors shut:

```text
[][doors = "shut"]_floor
```

Is this a state predicate, an action, or a temporal formula? Which line of a cfg does it belong on, `INVARIANT` or `PROPERTY`?

**4.** A shop spec has variables `stock` and `sold`. A teammate folds the owner's rule into the type invariant, and the cfg names only `TypeOK`:

```text
TypeOK == stock \in Nat /\ sold \in Nat /\ stock + sold = Stock
```

A bug in `Sell` records the sale but forgets to lower `stock`. Does TLC catch the bug? If it does, what does its report say went wrong?

**5.** A clock has variables `hr` and `min`, and `HourTick` is an action that moves the hour hand on by one. A minute tick takes the clock from `hr = 3, min = 15` to `hr = 3, min = 16`. Does that step break the action property below?

```text
[][HourTick]_hr
```

**6.** A teammate writes this, where `Next` is an action:

```text
Spec == Init /\ []Next
```

What happens when you run `./tla check` on it: a pass, a violation, a TLC error, or a parse error? Why?

**7.** A run of TLC reports no violation. It explored only the initial state: none of the three actions in `Next` ever fired. Is this evidence that the invariant holds for the system you meant to model?

**8.** The clock of item 5 has `Spec == Init /\ [][Next]_<<hr, min>>`, where `Next` is the minute tick: `min` moves on by one, wrapping to 0 and moving `hr` on when it wraps. Is a step from `hr = 3, min = 15` to `hr = 3, min = 15` allowed by `Spec`? Is it a step of `Next`?

**9.** In a shop spec:

```text
sold <= Stock
```

Is this a state predicate, an action, or a temporal formula? Which line of a cfg does it belong on?

**10.** A spec has variables `x` and `y`. One of its actions is:

```text
/\ x < 2
/\ x' = x + 1
```

As mathematics, what does this action say about `y'`? What does TLC do when it tries to compute a step of it?
