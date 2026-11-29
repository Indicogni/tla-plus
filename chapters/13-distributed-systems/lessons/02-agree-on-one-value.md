---
id: 13-02
title: Agree on one value
minutes: 45
track: core
lab: trace-theater
lab_model: 13-distributed-systems/specs/NaiveDecree
recall: [13-01-a, 13-01-b, 06-04-a]
skills: [hostile-env, intent]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Two cards from 13-01 (why a yes vote blocks, and why fairness cannot unblock it) and one from 06-04 (mutual exclusion).

## COMMIT

The last lesson ended with a single coordinator whose crash blocks everyone. The fix people reach for is a group: several *acceptors*, so that losing one does not matter. Now the group must agree on one value, say which of two bookings wins, and stick to it.

The rules in `specs/NaiveDecree.tla` look reasonable. Work happens in numbered *ballots*, each with its own leader. A leader waits until a *quorum*, any majority of acceptors, has promised to ignore older ballots. Then it proposes a value. An acceptor votes for its ballot's proposal unless it has promised a newer ballot. A value is *chosen* once a quorum has voted for it in one ballot. The claim is `Agreement`: at most one value is ever chosen.

There is one detail. The leader proposes whatever value it likes. "The quorum promised, so the ballot is mine."

```commit
id: a
kind: choice
prompt: Three acceptors, two values, two ballots. TLC checks Agreement on NaiveDecree. What does it report?
choice: x | No violation. A chosen value has a majority behind it, any later ballot needs a majority too, and two majorities always overlap. | misc=overlap-is-enough
choice: y | A violation: two different values are chosen, in different ballots. | correct
choice: z | An error: two ballots proposing different values is not a well-formed model. | misc=confuses-error-violation
feedback: x | The overlap is real: some acceptor is in both majorities. But overlap only helps if that acceptor's old vote changes what the new leader does. Here the leader never asks.
feedback: z | Two leaders proposing different values is the ordinary case the protocol exists for. Nothing is malformed; the question is whether both can win.
```

```commit
id: b
kind: choice
prompt: SingleDecree adds one rule. Before proposing in ballot b, the leader looks at the votes its quorum cast in older ballots, and must propose the value of the newest one, if there is one. Does TLC find a violation now?
choice: x | No violation, and a value is chosen in both ballots. | correct
choice: y | Still a violation: the leader's quorum may not include anyone who voted for the chosen value. | misc=quorums-need-not-overlap
choice: z | Still a violation: an acceptor that promised ballot 2 can still vote in ballot 1 afterwards. | misc=ignores-guard
feedback: y | Any two majorities of the same set share a member. The quorum that chose and the quorum that promised overlap in at least one acceptor, and that acceptor reports its vote.
feedback: z | Read Accept's guard: an acceptor votes in ballot b only if it has not promised anything newer than b. A promise to ballot 2 closes ballot 1 for that acceptor for good.
```

## LAB

:::lab trace-theater model=13-distributed-systems/specs/NaiveDecree caption="What you're looking at: the trace in which NaiveDecree chooses two values. Watch the votes variable, and find the acceptor whose name appears in both ballots."
:::

Or in the terminal:

```sh
./tla check chapters/13-distributed-systems/specs/NaiveDecree.cfg
```

:::expected 13-distributed-systems/specs/NaiveDecree

:::reveal a
`Agreement` is violated, with a trace of {{fact 13-distributed-systems/specs/NaiveDecree trace_states}} states. One value is chosen in the first ballot and the other in the second. The two quorums share an acceptor, and that acceptor voted for both values.
:::

Then the protocol with the rule:

```sh
./tla check chapters/13-distributed-systems/specs/SingleDecree.cfg
```

:::expected 13-distributed-systems/specs/SingleDecree

:::reveal b
No violation of `Agreement` in {{fact 13-distributed-systems/specs/SingleDecree distinct}} distinct states, and the witness `ChosenTwice` is reached: one value chosen in both ballots. The second ballot did real work and still agreed with the first.
:::

## REASON

If you picked "no violation", you found the right fact and drew the wrong conclusion. Two majorities of three acceptors do share an acceptor. In the trace it is there, voting first for one value and then, one ballot later, for the other. Overlap puts a witness in the room. It does not make anyone listen to the witness.

:::math src=chapters/13-distributed-systems/specs/SingleDecree.tla
Why majorities overlap: if `2 * Cardinality(Q1) > Cardinality(Acceptors)` and the same holds for `Q2`, then the two sizes add up to more than the number of acceptors. Two subsets that big cannot be disjoint; they share at least one element. `Quorums` in the module is exactly the set of such subsets.
:::

So the second leader needs two things from its quorum. First, a promise: an acceptor that joins ballot b will never vote in an older ballot again. Without it, the leader's view of the older ballots could change after it looked. Second, a report: each acceptor in the quorum tells the leader its votes in older ballots, and the leader adopts the value of the newest one. `SafeIn` in the module says exactly that.

:::fold Write something before opening: an acceptor restarts and has forgotten its promise and its votes. What can go wrong?
Both rules break. It may vote in an old ballot it promised to ignore, and when a new leader asks for its votes it reports none, so the leader may propose a different value from the one already chosen. Real acceptors write the promise and the vote to disk before they answer. This model's acceptors never forget, which is an assumption, and 13-03's Core exercise makes the same choice explicit for elections.
:::

:::fold Write something before opening: why the value of the newest vote, and not of any vote the quorum reports?
An older vote may be for a value that was never chosen and never can be: its ballot lost. Suppose ballot 1 proposed one value and got a single vote, ballot 2 proposed the other and was chosen, and the new leader's quorum reports both votes. Adopting the ballot 1 value would contradict a chosen value. Older ballots may have chosen too, but any value chosen in an older ballot is the value the newest-voted ballot proposed, because that ballot's leader obeyed the same rule. So the newest vote carries every earlier choice. That is an induction over ballots, and it is the heart of the algorithm.
:::

Here is the same idea in the vocabulary of the last lesson. In two-phase commit a single coordinator decided, and its crash froze everyone. Here no single acceptor matters. Any majority can carry a ballot, and the overlap between majorities carries the decision from one ballot to the next.

:::fold Write something before opening: the module has no Crash action. Where did the crashes go?
In this model a crashed acceptor is one that takes no more steps. Every prefix in which an acceptor stops acting is a behavior of the spec, so its states are among those TLC checks. That covers crash-stop: an acceptor that halts and never returns. Losing state on restart is a different model, and the fold above says what it breaks. The cost of crash-stop shows up in liveness: if a majority goes silent, nothing is ever chosen, and no rule can change that.
:::

Liveness is the part to discuss, not check, at this level. A value is chosen only if some ballot's leader gets a quorum's promises and then a quorum's votes before a newer ballot starts. Two leaders that keep starting newer ballots can block each other for ever, and no fairness assumption about the acceptors fixes that. Real systems add a way to elect one leader and back off, which is the next lesson. A classic result by Fischer, Lynch and Paterson, cited under "Read more" in this chapter's `CONCEPTS.md`, says that no deterministic protocol can ensure agreement terminates in a fully asynchronous system where even one process may crash. Practical protocols keep safety independent of timing and make liveness depend on it. Independent of timing is not unconditional. Safety holds under these assumptions: crash-stop acceptors, or acceptors that keep their promises and votes on disk across a restart, and no malicious nodes. This model checks only crash-stop; 13-03-ex2, restart from disk, meets the same question in elections.

:::tlc src=chapters/13-distributed-systems/specs/SingleDecree.cfg
The cfg turns deadlock checking off. The model allows two ballots; once both are used up and every acceptor has voted or promised past them, nothing more can happen. That end belongs to the bound, not to the protocol. The comment says what the switch would also hide, a ballot stuck before it chose, and the witness `ChosenTwice` shows that both ballots got as far as choosing.
:::

:::did-not-show
The model has three acceptors, two values and two ballots. A leader reads its quorum's state in one step. Message loss and reordering are folded into that step, and this model does not check that the rule survives them. Acceptors crash only by stopping; none restarts with lost state, and none lies. Leaders are implicit, one per ballot. No liveness was checked, and learning the chosen value is not modelled. The evidence table on the reference page lists what each kind of check covers.
:::

## IN YOUR EDITOR

Check this lesson's exercises, and the two models above, with:

```sh
./tla check 13-02
```

When an agreement trace fails, list the votes by ballot on paper: one column per ballot, one row per acceptor. The acceptor that appears in two columns with different values is where the rule should have bitten. Then find the step where its ballot's leader proposed, and ask what that leader knew.

When an agreement check passes, read the witness before the verdict. `ChosenTwice` says a value was chosen in both ballots. Ballot 2's quorum always includes a ballot 1 voter, so the leader of ballot 2 had to act on an earlier vote. The witness shows that case was searched, not that the rule is needed: `NaiveDecree` can reach the same state by luck. A pass in which only one ballot ever got as far as choosing would say nothing about the newest-vote rule, which is the whole point of this lesson.

## PRACTICE

**Warm-up.** Acceptors promise and leaders propose, but nobody votes. Write `Accept`, then break its guard and read the trace.

**Core.** A teammate moves from three acceptors to four with a one-line change to `Quorums`, checked with three. Check four, find the quorums that survive it, and decide what the end of the ballots means.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 13-02, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "13-02 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 13-02-a
q: Two majorities of the same acceptors always share a member. Why is that not enough to keep two ballots from choosing different values?
a: The shared acceptor's old vote must change what the new leader proposes. Without the rule that the leader adopts its quorum's newest vote, nobody listens to it.
```

```card
id: 13-02-b
q: SingleDecree has no Crash action. How does the model cover acceptor crashes?
a: A crashed acceptor is one that takes no more steps. Every prefix in which an acceptor stops acting is a behavior of the spec, so its states are among those TLC checks. That covers crash-stop only; an acceptor that restarts with lost state is a different model.
```
