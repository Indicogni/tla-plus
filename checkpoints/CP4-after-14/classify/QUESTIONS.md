<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP4 classify · Ten quick calls

**Time:** about 20 minutes. No tools: answer from what you know, then mark yourself against `solutions/checkpoints/CP4-after-14/classify/ANSWERS.md`.

For each item, write your answer and one line of reason. A reason that would convince a teammate counts; a lucky guess does not. The items are in no particular order, and nothing tells you which chapter each comes from.

**1.** A storage server sometimes acknowledges a write before the write reaches the disk. A teammate writes the requirement and checks it:

```tla
AckedIsDurable == acked => onDisk
```

```text
PROPERTY AckedIsDurable
```

TLC finds no violation. Is `AckedIsDurable` a state predicate, an action or a temporal formula? What did TLC check, and what one-word change to the cfg makes the check mean what the teammate meant?

**2.** A leader-election spec has two requirements: (a) "never two leaders in the same term", (b) "sooner or later there is a leader". In the model, servers may crash at any moment, as often as they like, and the network may lose any message. Safety or liveness, each? Which one can TLC usefully check in this model as it stands, and what has to be added to the model before the other one can hold?

**3.** A TraceSpec for a key-value store has this action:

```tla
MatchGet ==
    /\ Is("get")
    /\ store[Entry.k] = Entry.v
    /\ UNCHANGED << store, up >>
    /\ l' = l + 1
```

State predicate, action or temporal formula? Seen as a step of the store's own spec, whose variables are `store` and `up`, what kind of step is it, and why is that allowed?

**4.** Three servers raise their hands to lead, and the one with the smallest id wins: `CHOOSE s \in hands : \A t \in hands : s <= t`. (a) Should the servers be model values or numbers? (b) May you declare them a symmetry set?

**5.** A model keeps its messages in flight as a set, `net`. `Send(m)` adds `m` to `net`. `Receive(m)` needs `m \in net`, acts on it, and leaves `net` unchanged. Can this network deliver one message twice? Can it deliver two messages in the opposite order from how they were sent? Can it lose a message?

**6.** A server spec has three variables, `up`, `mem` and `disk`, and this action:

```tla
Crash ==
    /\ up
    /\ up' = FALSE
    /\ mem' = FALSE
```

In the logic, what may `disk` do in a `Crash` step? And what does TLC do when it meets this action?

**7.** Two worker threads share a lock. Each thread, over and over, may `Want` the lock (it starts waiting), `Acquire` it when it is free, and `Release` it when its work is done. A thread may also stay idle for as long as it likes. The requirement: a thread that wants the lock gets it sooner or later. Which of `Want`, `Acquire` and `Release` should carry a fairness condition, and which should not? Say why for each, in one line. Whether a condition is weak or strong is not part of this item.

**8.** A lease spec keeps time in a variable `now` that `Tick` increases by one, for ever. TLC never finishes. Teammate A adds `CONSTRAINT now <= 4`. Teammate B rewrites the spec so that each lease holds a countdown that stops at 0, and drops `now`. Which change is a limit on the search, and which is a change of abstraction? What may each of them claim when TLC then finds no violation? A could instead have written `ACTION_CONSTRAINT now' <= 4`. Is that different, and how?

**9.** Two PlusCal processes each run this, under one label:

```text
Bump:
  tmp := count;
  count := tmp + 1;
```

Can the other process take a step between the two assignments? Once both are done, what values can `count` have, starting from 0? What changes if `count := tmp + 1;` gets a label of its own?

**10.** Your team replayed fifty production logs of the payment service through the TraceSpec, and `./tla` accepted every one. Write the sentence about this result that you would put in the release notes.
