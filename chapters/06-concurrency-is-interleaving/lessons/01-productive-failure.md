---
id: 06-01
title: Productive failure
minutes: 40
track: essentials
lab: interleavings
lab_model: 06-concurrency-is-interleaving/specs/MCSeatReserve.explore
recall: [00-01-a, 00-02-a, 03-02-a]
skills: [hostile-env, counterexamples]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from chapter 00 on what has to happen for a transfer's balance to go wrong, one on the difference between a state and an interleaving, and one from chapter 03 on why an invariant's trace stops at the bad state.

On the essentials track? This chapter's specs use model values, `Cardinality`, function sets and `|->` from chapter 05, which that track skips. Read the recaps of 05-01, 05-02 and 05-05 in `chapters/05-just-enough-set-theory/CONCEPTS.md` before you go on.

## COMMIT

An airline's booking service has one function that matters:

```text
def reserve(client):
    if sold < SEATS:      # check: is a seat free?
        sold = sold + 1   # book it
```

The `if` guards the write. Nobody books unless a seat is free. The service runs on many threads, and tonight's flight has one seat left. Two clients press "Book" at the same moment.

Before you read on, take two minutes and write, on paper or in `NOTES.md`, a three-sentence argument that this code never sells more seats than the plane has. Make it the argument you would give in a design review. You will need it later in this lesson.

`specs/SeatReserve.tla` models the code: two clients, `Seats = 1`, and one step per line of `reserve()`. Its cfg checks `NoOverbooking == sold <= Seats` in every reachable state.

```commit
id: a
kind: choice
prompt: TLC checks NoOverbooking on SeatReserve with two clients and one seat. What does it report?
choice: x | No violation: the if makes sure nobody books without a free seat. | misc=assumes-atomic-steps
choice: y | A violation: both clients book, and two seats are sold. | correct
choice: z | A violation, but only because sold = sold + 1 is itself a read and a write that can collide. | misc=confuses-lost-update-with-stale-check
feedback: x | The if makes sure a seat was free when the client looked. It says nothing about the moment the client books. Between those two lines, the other client can do anything it likes.
feedback: z | In this model the booking is one step: sold goes up by exactly one, no write is lost. The problem is earlier and simpler. A client books on the strength of a check that is no longer true.
```

```commit
id: b
kind: choice
prompt: If TLC finds an overbooking, its trace orders four steps, a check and a booking per client. Which order must it be?
choice: x | Client 1 checks and books, then client 2 checks and books. | misc=assumes-atomic-steps
choice: y | Both clients check before either one books. | correct
choice: z | Any order of the four steps overbooks, as long as both clients run. | misc=assumes-all-orders-bad
choice: w | The two bookings must happen at the same instant. | misc=race-needs-simultaneity
feedback: x | Run that order by hand. When client 2 checks, sold is already 1, the check fails, and client 2 goes home without a seat. One client at a time is the order your tests run, and it is safe.
feedback: z | Try "client 1 checks, client 1 books, client 2 checks". The third step sees a full flight, and client 2 goes home. Some orders are safe, so the bug needs a particular shape. Find the shape.
feedback: w | In this model every step is one client's step, so nothing happens at the same instant: a spec has joint steps only if it writes one. The bad orders are bad because of what comes between the steps, not because two steps coincide.
```

## LAB

:::lab interleavings model=06-concurrency-is-interleaving/specs/MCSeatReserve.explore caption="What you're looking at: every run of the two clients, unfolded as a tree. A state several orders reach repeats here; TLC visits it once. TLC marked the leaves where more seats are sold than exist; read one's path."
:::

Expand the tree until every branch ends. Pick a marked leaf and read its path from the top: which steps came before the first booking? Then pick an unmarked leaf and find the step where its path left the bad ones behind. Count the leaves, then the marked ones. Is the bug rarer or more common than you expected?

Or in the terminal:

```sh
./tla check chapters/06-concurrency-is-interleaving/specs/SeatReserve.cfg
```

:::expected 06-concurrency-is-interleaving/specs/SeatReserve

:::reveal a
TLC reports that `NoOverbooking` is violated, with a trace of {{fact 06-concurrency-is-interleaving/specs/SeatReserve trace_states}} states. At the end, `sold` is 2 on a plane with one seat: both clients booked.
:::

:::reveal b
Both checks come first. Every overbooking run has that shape, not only the one TLC printed: a client books only after a check that saw a free seat, and once anyone has booked, no check sees one. So both checks must happen while `sold` is still 0.
:::

## REASON

If you picked "no violation", look at the argument you wrote. It probably says something like "the `if` ensures a seat is free before the booking". That sentence is true of one client running alone. It quietly assumes nothing happens between the `if` and the line under it. With two clients, something can.

Here is TLC's trace again, changed variables only:

{{trace 06-concurrency-is-interleaving/specs/SeatReserve}}

Read the `pc` column. `pc[c]` is client `c`'s *program counter*: the line it will run next. TLC prints a function from clients to values as `(c1 :> "book" @@ c2 :> "check")`, read "c1 maps to book, and c2 maps to check". The trace says: one client checks and sees a free seat. Then the other client checks, and also sees a free seat, because nobody has booked yet. Then both book.

:::fold Write something before opening: at the moment a client books, what does its check tell it?
Nothing about now. The check found that `sold < Seats` was true at the moment of the check. By the time the client books, that fact is old news. A check is a statement about the past, and the booking acts as if it were about the present.
:::

That is the whole bug, and it has a name: *check-then-act*. A process tests a condition on shared data, then acts on the result in a separate step, and another process changes the data in between. You have seen its cousin. Chapter 00's transfers read a balance and wrote it back later, so a write could erase another write. Here no write is erased. Each booking adds exactly one. The damage comes from a decision made on stale information.

Why did your argument miss it? Because arguments about code are written one thread at a time. Concurrency means the steps of different processes can be *interleaved*: between any two steps of one client, the other client may take none, one, or all of its steps. A spec says this directly:

```tla src=chapters/06-concurrency-is-interleaving/specs/SeatReserve.tla
Next ==
    \/ \E c \in Clients :
        \/ Check(c)
        \/ Book(c)
    \/ Finished
```

`\E c \in Clients` is read "there is some client c such that". A step of the system is one step of some client, any client. Nothing says whose turn it is.

:::math src=chapters/06-concurrency-is-interleaving/specs/SeatReserve.tla
`Next` is a disjunction over clients, so every step of a behavior that changes something is one client's `Check` or `Book`; the only other steps are `Finished` and stuttering, which change nothing. No step moves two clients. A behavior of the whole system is one interleaving of the clients' steps. The set of behaviors the spec allows contains every interleaving, and the invariant must hold in every state of every one of them.
:::

`Finished` is the step that says every client is done and nothing changes. Lesson 06-05 is about why it is there.

:::fold Write something before opening: a stress test runs reserve() from two threads a million times. Does it find this bug?
Sometimes. The bad orders need the second check to land between the first check and the first booking, a window of a few instructions. On one core, the scheduler rarely switches between two adjacent lines; on many cores, the two threads must reach those lines within nanoseconds of each other. A million runs may hit it, or none may, and a pass tells you only that this machine, today, did not hit it. TLC does not sample orders. It visits every state reachable by any interleaving, which is enough to check an invariant on all of them.
:::

Now put that fold next to the lab. If you counted the tree's leaves, the marked ones were not a rare few. So how can a stress test miss a bug that many branches of the tree reach?

:::fold Write something before opening: the tree says bad orders are common, the stress test says they are rare. Which one is wrong?
Neither. The tree counts orders. It gives every branch the same weight, because it asks only whether an order is possible. A real machine is not fair to orders. In a two-thread stress test, "check, then book, with nothing in between" is what you get almost every time: one core rarely switches threads between two adjacent lines, and many cores rarely line two threads up that closely. Under real load, with many requests overlapping, the window is hit more often. TLC answers "can this happen?", never "how often?". For a booking system the first question is the one that matters: a bug that happens once a month still sells a seat twice.
:::

:::tlc src=chapters/06-concurrency-is-interleaving/specs/SeatReserve.cfg
`./tla` prints each trace step with its action name, here `Check` or `Book`, but not which client took it. To see who moved, compare the `pc` values before and after the step: the client whose entry changed is the one that stepped.
:::

So your written argument was not useless. It was an argument about the wrong system: one client at a time. The model is the system you actually have, and TLC read every order of it. The rest of this chapter is about building such models on purpose, and about the ways they can mislead you.

:::did-not-show
This model has two clients and one seat; more clients or seats are other models. It treats the booking as one indivisible step, which Python's `sold = sold + 1` is not (lesson 06-03 returns to this). It shows that a bad order exists, not how often a real scheduler picks it. Payments, cancellations and the database are abstracted away.
:::

## IN YOUR EDITOR

The model is `chapters/06-concurrency-is-interleaving/specs/SeatReserve.tla`. Check this lesson's exercises with:

```sh
./tla check 06-01
```

The lesson's run, as `./tla` prints it:

{{output 06-concurrency-is-interleaving/specs/SeatReserve}}

When a trace has a `pc` variable, read it column by column. Follow one process's entry down the trace and you have that process's view: the lines it ran, in order. Then look at what the other process did between two of those lines. The bug is almost always in that gap.

## PRACTICE

**Warm-up.** Three clients, two seats. Write the booking step yourself and predict the trace before you run it.

**Core.** A teammate's fix: check again, right before booking. Model the second check, and find out what it buys.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 06-01, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "06-01 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 06-01-a
q: Why is "the if checks for a free seat before booking" not an argument that check-then-act code is safe?
a: The check is true when it runs. Another process can change the data before the act, so the act relies on a fact that may be stale.
```

```card
id: 06-01-b
q: In a spec, what does Next == \E c \in Clients : Check(c) \/ Book(c) say about who runs next?
a: Nothing fixed: every step is a step of some client, any client. So the behaviors include every interleaving of the clients' steps, and TLC visits every state any of them reaches.
```
