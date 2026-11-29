---
id: 06-04
title: Mutual exclusion
minutes: 45
track: essentials
lab: none
recall: [06-03-a, 06-01-a, 03-03-b]
skills: [hostile-env, counterexamples]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 06-03 on what a coarse model's pass shows, one from 06-01 on check-then-act, and one from chapter 03 on how `./tla` checks that a witness is reachable.

## COMMIT

Two processes share something that only one may use at a time: a printer, a file, a deploy slot. The code that uses it is the *critical section*. The requirement, *mutual exclusion*, is that the two are never both inside at once:

```tla src=chapters/06-concurrency-is-interleaving/specs/NaiveMutex.tla
MutualExclusion == \A p \in Procs : pc[p] = "inside" => pc[Other(p)] # "inside"
```

`=>` is read "implies", and `Other(p)` is the process that is not `p`. Suppose your machine has no lock instruction: a step can read one shared word or write one, never both. Each process has a flag, and three attempts follow. In all of them a process may also leave for good instead of entering again.

**Attempt 1,** `specs/NaiveMutex.tla`: wait until the other flag is down, then raise yours and go in.

```commit
id: a
kind: choice
prompt: TLC checks MutualExclusion on attempt 1. What does it report?
choice: x | No violation: a process goes in only when the other's flag is down. | misc=assumes-atomic-steps
choice: y | A violation: both look while both flags are down, then both raise their flags and go in. | correct
choice: z | A deadlock: each process sees the other's flag up and waits. | misc=deadlock-means-bug
feedback: x | You have seen this one: it is 06-01's check-then-act. The look and the raise are two steps, and the other process can look in between.
feedback: z | That would need both flags up before either looks. In attempt 1 a flag goes up only after its owner has already looked and seen the other one down.
```

**Attempt 2,** `specs/FlagMutex.tla`: raise your flag first, then wait until the other flag is down.

```commit
id: b
kind: choice
prompt: TLC checks attempt 2, with deadlock checking on. What does it report?
choice: x | No violation and no deadlock: raising first closes the window. | misc=safe-means-done
choice: y | A deadlock: both raise their flags, then each waits for the other's to drop. | correct
choice: z | A deadlock, but only in the state where both processes have left for good. | misc=finished-still-reported
feedback: x | It does close the window: MutualExclusion holds. But a mutex that keeps people out by never letting anyone in is not finished. Ask what each process can do once both flags are up.
feedback: z | Ask whether that state has a step in this model. Then ask what each process can do once both flags are up.
```

## LAB

The three attempts:

```sh
./tla check chapters/06-concurrency-is-interleaving/specs/NaiveMutex.cfg
./tla check chapters/06-concurrency-is-interleaving/specs/FlagMutex.cfg
./tla check chapters/06-concurrency-is-interleaving/specs/TurnMutex.cfg
```

Read each run with one question: is the bad state one where two processes are inside, or one where nobody can move? The first breaks the requirement. The second breaks the system while the requirement still holds.

:::expected 06-concurrency-is-interleaving/specs/NaiveMutex

:::reveal a
A violation of `MutualExclusion`, after {{fact 06-concurrency-is-interleaving/specs/NaiveMutex trace_states}} states. In every shortest run that reaches it, both processes pass the look before either raises its flag; then both raise and walk in.
:::

:::expected 06-concurrency-is-interleaving/specs/FlagMutex

:::reveal b
A deadlock, after {{fact 06-concurrency-is-interleaving/specs/FlagMutex trace_states}} states: both flags are up and both processes wait. Each one's next step needs a flag that only the other can lower. Raising first never lets both in, and it can stop letting anyone in at all.
:::

## REASON

If you picked "no violation and no deadlock" for the flag-first attempt, you fixed safety and stopped looking. Mutual exclusion is easy to get on its own: never let anyone in. A useful mutex must also keep the doors working.

How good does the flag-first attempt look if you ask it only about safety? `specs/FlagMutex.safety.cfg` turns deadlock checking off, with a comment that says why and what it hides, so that TLC searches every reachable state:

```sh
./tla check chapters/06-concurrency-is-interleaving/specs/FlagMutex.safety.cfg
```

{{output 06-concurrency-is-interleaving/specs/FlagMutex.safety}}

No violation, every action fired, and the witness shows a process inside. Every green light from chapter 03 is on. The one check that sees the jam is the deadlock check, the check that is easiest to switch off. Keep that in mind for this chapter's review.

:::fold Write something before opening: the safety run says a process gets inside. The default run says the system can jam. How can both be true?
They are about different runs. Some behaviors reach a state with one process inside: one process raises its flag and goes in before the other raises its own. Other behaviors raise both flags first, and those stop for good. A witness shows that a good state is reachable on some path. It says nothing about the paths that never get there.
:::

**Attempt 3,** `specs/TurnMutex.tla`, gives up on flags. One shared variable, `turn`, says who may enter; a process waits for its turn and hands it over on the way out. Only the holder of the turn can be inside, so two never are. And yet:

{{output 06-concurrency-is-interleaving/specs/TurnMutex}}

:::fold Write something before opening: TurnMutex deadlocks almost at once. Who is stuck, and on what?
The process holding the turn has left for good, and the other one waits for a turn that only the departed process could hand over. Strict turns make each process depend on the other wanting in. A printer that you may use only after your colleague has used it is not much of a printer.
:::

So the raised-first flags are safe, and the strict turn never lets two processes wait on each other: each is half an answer. Gary Peterson's algorithm (1981) is the two halves together, and it needs no lock instruction, only ordinary reads and writes. It is in `specs/PetersonByHand.tla`:

1. Raise your flag: "I want in".
2. Give the turn to the other process: "after you".
3. Wait until the other's flag is down or the turn is yours, then go in.

```tla src=chapters/06-concurrency-is-interleaving/specs/PetersonByHand.tla
Enter(p) ==
    /\ pc[p] = "wait"
    /\ \/ ~flag[Other(p)]
       \/ turn = p
    /\ pc' = [pc EXCEPT ![p] = "inside"]
    /\ UNCHANGED << flag, turn >>
```

:::fold Write something before opening: both processes raise their flags, then both write turn. Who goes in?
The one that wrote `turn` first. The second write wins, and it names the first writer, so the second writer politely waits. Exactly one of the two sees "the turn is mine"; the other sees a raised flag and a turn that is not its own. That is the tie-break attempt 2 lacked.
:::

:::fold Write something before opening: why can't both be inside?
Suppose both are. Each wrote `turn` before it last looked at the door. Take the one that wrote it last; call it q, so `turn` names the other, p. p raised its flag before its own write, which came before q's, so when q looked, p's flag was up and the turn was p's: q's way in was shut. It stays shut while p is inside, because only p can lower p's flag, and only p can write `turn` again.
:::

That is an argument on paper. Now let TLC check every reachable state:

{{output 06-concurrency-is-interleaving/specs/PetersonByHand}}

The witness `BothWaiting` has both processes at the door with both flags up, where only `turn` decides who goes in: the tie-break really ran. `Contended` shows the door holding one process back while the other is inside. `AloneInside` shows a process going in after the other has left for good. The strict turn manages that only when the process that left had handed over the turn first; Peterson does not care who held it.

:::tlc src=chapters/06-concurrency-is-interleaving/specs/PetersonByHand.cfg
Every Peterson step but one reads or writes a single shared variable. `Enter` reads two, `flag[Other(p)]` and `turn`, in one step, while the real busy-wait loop reads them one after the other. That is a coarsening, and 06-03 told you what a coarse pass is worth: this pass is evidence about a wait that reads both at once. This lesson does not check the version with two separate reads.
:::

:::did-not-show
Two processes; the n-process version, in the same paper, is a different spec. Each read and write is seen by the other process at once and in program order; most real CPUs and compilers reorder memory operations, so real code would need fences. In real code, use your platform's mutex or atomic instructions: Peterson is here because it is small enough to check, not as a lock to deploy. Nothing here says a waiting process eventually gets in: that is liveness, chapters 09 and 10.
:::

## IN YOUR EDITOR

The four models are in `chapters/06-concurrency-is-interleaving/specs/`. Check this lesson's exercises with:

```sh
./tla check 06-04
```

When TLC reports a deadlock, go to the last state and write one line per process: where its `pc` is, and what its next step is waiting for. If the waits form a circle (each waiting for something only the other can do), you have found it. If one process waits for something nobody can ever do, look for a step that is missing.

When you design a mutex in a model, check it in this order. First, `MutualExclusion` with deadlock checking on. Second, a witness in which both processes wait at the door with their flags up, so you know the tie-break ran. Third, a witness in which a process gets in after the other has left for good. Only then ask the questions TLC cannot answer here: memory order on your hardware, and whether a waiting process eventually gets in.

## PRACTICE

**Warm-up.** Write `MutualExclusion` yourself and watch attempt 1 break it.

**Core.** A teammate wrote Peterson from memory, with the two writes the other way round. Find out whether the order matters, and fix it.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 06-04, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "06-04 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 06-04-a
q: Raising your flag before waiting makes two flags safe. What does it break, and how does Peterson repair it?
a: Both can raise their flags and then wait for each other for ever: a deadlock. Peterson adds a turn variable that each gives away after raising its flag; when both want in, the one who gave the turn away last waits.
```

```card
id: 06-04-b
q: Mutual exclusion holds in a model. Name two things that pass has not shown about the real mutex.
a: That a waiting process eventually gets in: no liveness property was checked, and one would hold only under a fairness assumption (chapters 09–10). And that the hardware runs the reads and writes in program order: most real CPUs and compilers reorder, so fences are needed.
```
