---
id: 00-02
title: Every interleaving
minutes: 30
track: essentials
lab: interleavings
lab_model: 00-the-bug-your-tests-wont-find/specs/Transfer.explore
recall: [00-01-a, 00-01-b]
skills: [counterexamples, evidence]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Two cards from the last lesson: what has to happen for the balance to come out wrong, and why sequential tests never see it. Answer each one in your head before you reveal it. (From the next lesson on there are three. This early in the course, only two earlier cards exist.)

## COMMIT

Each transfer takes three steps: Read, Debit, Credit. Its own steps always happen in that order, but the other transfer's steps can slot in anywhere between them. One complete run of both transfers takes six steps in some order. We call that order an *interleaving*: the two transfers' steps, shuffled together like two halves of a deck of cards, with each half keeping its own order.

```commit
id: a
kind: choice
prompt: Each transfer takes three steps, Read, Debit, Credit, and the other transfer's steps can slot in between. Count every interleaving of the two transfers. What share of them end with a wrong balance in account `a`?
choice: w | Fewer than a quarter: a race is one unlucky order. | misc=assumes-impossible
choice: x | At least a quarter, but no more than half. | misc=assumes-impossible
choice: y | More than half, but not all. | correct
choice: z | All of them: whenever the two transfers' steps mix, the balance goes wrong. | misc=assumes-impossible
feedback: w | The bad pattern is not one exact order. It is a condition, "both reads come before either debit", and a lot of orders meet it. Count them in the lab.
feedback: x | Did you count only the orders where the first transfer reads first? The reads can come in either order, and both are bad. Count the other half too.
feedback: y | Right, and that surprises most people. Hold on to the surprise: the reason a bug that lives in most orders still slips past is the point of this lesson.
feedback: z | Mixing is not enough. If one transfer debits before the other reads, the second reader sees the new balance and the sum comes out right, even when the remaining steps are mixed. Warm-up order 1 below is one of those.
```

```commit
id: b
kind: choice
prompt: Two interleavings are identical except that the two Credit steps at the end come in the opposite order. Do they end in different states?
choice: x | Yes: a different order of steps is a different run, so it ends in a different state. | misc=counts-orderings
choice: y | No: both end in the same state. | correct
feedback: x | Different runs, yes. But a state is a snapshot of the values of the variables, and the credits add to the same total in either order. Two paths can end at the same snapshot.
feedback: y | Right. Adding 30 then 50 to what was paid gives the same total as adding 50 then 30, and nothing else differs.
```

## LAB

:::lab interleavings model=00-the-bug-your-tests-wont-find/specs/Transfer.explore caption="What you're looking at: every interleaving of the two transfers, unfolded as a tree from the state TLC starts in. Expand every branch, count the leaves, then count the ones where balance is not 20."
:::

Expand the whole tree. Count the leaves. Then count the leaves where `balance` is not 20. Write both numbers down before you open the reveal.

:::reveal a
More than half the leaves are bad, but not all. The interleavings where one transfer's debit lands before the other transfer's read come out right, and there are some of those even among orders that mix the steps. In the others both reads come first, and one write erases the other. REASON derives both counts by hand, so you can check what you counted.
:::

:::reveal b
Same state. The lab tree has a leaf for every interleaving, but TLC itself stored {{fact 00-the-bug-your-tests-wont-find/specs/Transfer.explore distinct}} distinct states in all, because many paths meet at the same snapshot. The tree is the unfolded view, for people. TLC keeps each distinct state once.
:::

## REASON

If you picked "fewer than a quarter", you are in good company. Most engineers picture a race as a needle in a haystack: one unlucky order out of millions. This race is not like that. Let's count, and be sure of the count by deriving it, not by trusting the picture.

**How many interleavings are there?** A run is six slots in a row. Three of the slots belong to `T1` and three to `T2`, and within each transfer the order is fixed: Read, then Debit, then Credit. So a run is fixed the moment you pick which three of the six slots are `T1`'s.

:::fold Write something before opening: how many ways are there to choose three slots out of six?
<!-- lint-allow: number reason=combinatorial derivation from the code's structure; the lab's TLC-generated tree shows the same leaf count -->
Twenty. The first of `T1`'s slots can go in 6 places, the second in 5 and the third in 4, which gives 6 × 5 × 4 = 120. But the three slots are not ordered among themselves (`T1` fills them in its own fixed order), and 3 × 2 × 1 = 6 orderings of the same three slots give the same choice. So 120 ÷ 6 = 20 interleavings.
:::

**How many are bad?** From the last lesson: the balance is wrong exactly when both reads happen before either debit.

:::fold Write something before opening: if both reads come before both debits, what do the first two slots hold?
The two reads. A debit cannot come first, because each transfer's debit needs its own read first, and by assumption no debit comes before the other read. A credit cannot come first either, since it needs its own debit. So the first two slots are `T1`'s read and `T2`'s read, in either order.
:::

<!-- lint-allow: number reason=combinatorial derivation from the code's structure; the lab's TLC-generated tree shows the same leaf count -->
Now finish the count. The two reads can be in either order: 2 ways. The remaining four slots hold `T1`'s debit and credit and `T2`'s debit and credit, each pair in its fixed order: choosing which two of the four slots are `T1`'s gives 4 × 3 ÷ 2 = 6 ways. That is 2 × 6 = 12 bad interleavings out of 20. Did you count 12 in the lab? If not, find the leaves you missed.

**Then why does nobody see it?** Here is the subtle part, and the honest part. Counting interleavings is not the same as measuring how often each one happens. A real machine does not pick an interleaving at random. The scheduler lets a thread run for a while, often long enough to finish a whole short function, before it switches. The gap between a transfer's Read and its Debit is a few lines of Python. For the bug to show, the other thread has to start its Read inside that gap. In terms of orders, the bad ones are common. In terms of time, the window is tiny.

So you get a bug that is in most of the interleavings and almost none of the test runs. That is exactly the kind of bug a model checker is for. TLC does not wait for the scheduler to be unlucky. It treats every interleaving as possible, because in principle every one is.

**The three-step window.** Look at what the bad runs have in common. One transfer reads, then the other transfer reads, and only then does either one debit. Which debit comes first does not matter. Once both reads are in before any debit, the outcome is fixed: whichever debit lands second erases the first. Everything after that, the second debit and the two credits, only carries out the damage. When you look at the trace TLC prints in lesson 00-03, look for two Reads followed by a Debit.

**Interleavings, states and steps.** Three words have come up, and they mean different things.

- A *state* is a snapshot: a value for every variable. In `Transfer.tla` the variables are `balance`, `paid`, each transfer's next step `pc`, and the balance each transfer read, `seen`.
- A *step* is a move from one state to the next. Every step here is one transfer doing one of its three things.
- An *interleaving* is one order of all six steps. Running it from the start passes through a sequence of states, one more than the number of steps. Chapter 01 calls a run's sequence of states a *behavior*, and explains why it never really ends.

Different interleavings can pass through the same state. That is what commit b was about. If `T1` and `T2` have both finished their debits, the order of the two credits does not change where you end up. TLC stores each distinct state once. The tree in the lab is TLC's state graph unfolded, so a state reached by two paths appears twice in the tree.

:::tlc src=chapters/00-the-bug-your-tests-wont-find/specs/Transfer.tla
TLC explores states, not paths. When it reaches a state it has already seen, it does not explore it again. That is why its state counts stay small while the number of paths can grow very fast. The interleavings lab rebuilds the paths from TLC's graph so that you can count them.
:::

:::did-not-show
TLC visited every reachable state of one model: two transfers, fixed amounts, an opening balance of 100. That covers every interleaving of that model, because each interleaving passes only through reachable states. It did not say how likely any interleaving is on a real machine, which is a different question that model checking does not answer. It did not look at three or more transfers, at a funds check that can fail, or at two credits racing on the same payee. Those are bigger models, not covered by this one.
:::

## IN YOUR EDITOR

The model is `chapters/00-the-bug-your-tests-wont-find/specs/Transfer.tla`, and the lab's configuration is `Transfer.explore.cfg` next to it. From the repository root:

```sh
./tla check 00-02
```

You should see:

{{output 00-the-bug-your-tests-wont-find/specs/Transfer.explore}}

The "witness" line says TLC reached a state where `LostUpdate` is true: both transfers are done and the balance is wrong. Lesson 00-03 explains how to read every line of this output.

## PRACTICE

**Warm-up: a worked example, then your turn.** Decide good or bad for each order, using only the rule "both reads before either debit".

Worked example, order 1: `T1` reads, `T1` debits, `T2` reads, `T2` debits, `T1` credits, `T2` credits. Find the two reads. Between them sits `T1`'s debit, so the reads are not both before a debit: good. Check with numbers: `T1` reads 100 and writes 70, `T2` reads 70 and writes 20. The credits mix with the debits, and it does not matter.

Your turn. For each order, find the two reads, decide, and give the final balance.

- Order 2: `T2` reads, `T1` reads, `T2` debits, `T2` credits, `T1` debits, `T1` credits.
- Order 3: `T1` reads, `T2` reads, `T1` debits, `T1` credits, `T2` debits, `T2` credits.
- Order 4: `T2` reads, `T2` debits, `T2` credits, `T1` reads, `T1` debits, `T1` credits.

Then check two of them in the lab.

:::fold Write something before opening: good or bad, and the final balance of each.
Order 2 is bad: both reads came first, and `T1` debits last, so the balance ends at 100 − 30 = 70. Order 3 is bad: `T2` debits last and the balance ends at 100 − 50 = 50. Order 4 is good: one transfer ran start to finish before the other, which is what every sequential test does, and the balance ends at 20.
:::

**Core.** In the lab, find a state that more than one path reaches, other than the start and the leaves. Write down two different paths into it and say which variables make it the same state.

:::fold Write something before opening: one possible answer.
"`T1` reads, `T1` debits, `T1` credits, `T2` reads" and "`T1` reads, `T1` debits, `T2` reads, `T1` credits" end up identical: `balance` is 70, `paid` is 30, `T1` is done, `T2` is about to debit, and both `seen` values match. The order of `T1`'s credit and `T2`'s read does not show in any variable.
:::

**Stretch (optional).** Add a third transfer, `T3`, that sends 10 from the same account. Without the lab, work out how many interleavings there are, and state the rule for when a transfer's debit is lost.

:::fold Write something before opening: the count and the rule.
<!-- lint-allow: number reason=combinatorial derivation from the code's structure, the same method as the two-transfer count, which the lab's TLC-generated tree confirms -->
Nine slots, three per transfer: choose `T1`'s three slots, then `T2`'s three from the six left, and `T3` takes the rest. That is 84 × 20 = 1,680 interleavings. A transfer's debit is lost when another transfer read before that debit was written and wrote after it. In other words, a debit survives only if every transfer that writes later read after it.
:::

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 00-02. For the first, explain in your own words why most interleavings are bad and yet the bug is rare in practice. Then compare with "00-02 check your explanation" in `HINTS.md`.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

## CARDS

```card
id: 00-02-a
q: What is the difference between a state and an interleaving?
a: A state is a snapshot of every variable's value. An interleaving is one order of all the steps of a run; running it passes through a sequence of states. Many interleavings can pass through the same state.
```

```card
id: 00-02-b
q: Most interleavings of the two transfers are bad. Why is the bug still rare in real runs?
a: A real scheduler does not pick interleavings at random. The bad ones need the other thread to read inside a tiny window between this thread's Read and Debit, so they are common in the count and rare in time.
```
