---
id: 07-01
title: Read the translation first
minutes: 45
track: core
lab: none
recall: [03-05-b, 01-03-a, 06-05-a]
skills: [abstraction, counterexamples]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from chapter 03 on what `CHECK_DEADLOCK FALSE` changes, one from chapter 01 on why a behavior never ends, and one from 06-05 on deadlock as TLC reports it.

## COMMIT

In chapter 06 you wrote program counters by hand. `specs/BankTransferByHand.tla` is one more of those: two transfers, `t1` and `t2`, each move `Amount = 3` from Alice to Bob in three steps (read Alice's balance, write it back minus the amount, credit Bob), and nothing else. There is no step for "everyone has finished".

`specs/BankTransferPlusCal.tla` says the same thing in PlusCal, a small language of processes, assignments and labels that a translator turns into TLA+:

```tla
process transfer \in Transfers
variables seen = 0;
begin
  Read:   seen := alice;
  Debit:  alice := seen - Amount;
  Credit: bob := bob + Amount;
end process;
```

Both cfgs have the same lines: `INVARIANT TypeOK`, and deadlock checking left on. For the hand-written spec, TLC reports a deadlock once both transfers are done. For the PlusCal one it does not: chapter 06 promised that the translator adds a step for that moment, and this lesson reads it.

`specs/BankTransferCapped.tla` is the PlusCal version with one change. Bob's account is a prepaid card that holds at most `Cap = 5`, so a credit waits until it fits:

```tla
  Credit: await bob + Amount <= Cap;
          bob := bob + Amount;
```

`await P` is read "wait until P". With `Amount = 3`, the first credit fits and the second never will. The cfg lines are the same as before, plus the cap, and the translator writes its extra step into this module too.

```commit
id: a
kind: choice
prompt: BankTransferCapped is translated like BankTransferPlusCal, so its Next has the extra step, and deadlock checking is on. What does TLC report?
choice: x | No violation: the translator's extra step gives the end of the run a successor. | misc=pluscal-never-deadlocks
choice: y | A deadlock: one transfer finishes, and the other waits at Credit for good. | correct
choice: w | No violation: a transfer waiting at an await is still running, so the state is not stuck. | misc=await-is-busy-wait
feedback: x | The extra step is guarded: it is possible only when every process has finished. Here one transfer is still at Credit, so the final state has no successor, and TLC reports it.
feedback: w | In the translation the await is one more conjunct of Credit. While it is false, Credit is not a step at all; the transfer does not keep trying. A state with no possible step is a deadlock, whatever the processes are waiting for.
```

```commit
id: b
kind: choice
prompt: The uncapped PlusCal version passes. Compare its distinct states with the hand-written spec run with deadlock checking off (BankTransferByHand.ends.cfg).
choice: x | More: the extra step at the end adds a state. | misc=stutter-adds-states
choice: y | The same number. | correct
choice: z | Fewer: the translator merges steps that cannot interfere. | misc=pluscal-is-different-spec
feedback: x | The extra step changes nothing, so it leads from the final state back to the final state. A step that changes nothing never reaches a new state. TLC counts it among the generated states, never among the distinct ones.
feedback: z | The translator never merges labels. Each label becomes exactly one action, the same one you would write by hand. If you want fewer steps, you remove labels yourself, and that changes the model (07-02).
```

## LAB

Run all three, hand-written first:

```sh
./tla check chapters/07-pluscal/specs/BankTransferByHand.cfg
./tla check chapters/07-pluscal/specs/BankTransferPlusCal.cfg
./tla check chapters/07-pluscal/specs/BankTransferCapped.cfg
```

:::expected 07-pluscal/specs/BankTransferByHand

:::expected 07-pluscal/specs/BankTransferPlusCal

:::expected 07-pluscal/specs/BankTransferCapped

The PlusCal runs start with a line the first does not have: `./tla` ran the PlusCal translator before SANY. Open `specs/BankTransferPlusCal.tla` and scroll past the algorithm. The block between `\* BEGIN TRANSLATION` and `\* END TRANSLATION` is the translator's output, and it is what TLC checked.

:::reveal a
A deadlock, after a trace of {{fact 07-pluscal/specs/BankTransferCapped trace_states}} states. In the last state one transfer is `"Done"` and the other is at `Credit`, where `bob + Amount <= Cap` is false for good: only a credit changes `bob`, and the only credit left is the one waiting. The uncapped PlusCal version finds no violation in {{fact 07-pluscal/specs/BankTransferPlusCal distinct}} distinct states, and the hand-written one deadlocks after a trace of {{fact 07-pluscal/specs/BankTransferByHand trace_states}} states, with both transfers done. The difference between those three endings is one disjunct of `Next`, called `Terminating`, and its guard.
:::

:::reveal b
The same number: {{fact 07-pluscal/specs/BankTransferByHand.ends distinct}} distinct states by hand with deadlock checking off, {{fact 07-pluscal/specs/BankTransferPlusCal distinct}} in PlusCal. The generated counts differ ({{fact 07-pluscal/specs/BankTransferByHand.ends generated}} and {{fact 07-pluscal/specs/BankTransferPlusCal generated}}), because TLC also computes `Terminating`'s step out of the final state, and that step lands where it started.
:::

## REASON

If you picked "no violation", you remembered chapter 06's promise, that the translator adds a step for the end of the run, and stretched it one state too far. The step exists, and it is more careful than that. Before reading it, put the translation next to the hand-written action:

```tla
Read(self) == /\ pc[self] = "Read"
              /\ seen' = [seen EXCEPT ![self] = alice]
              /\ pc' = [pc EXCEPT ![self] = "Debit"]
              /\ UNCHANGED << alice, bob >>
```

```tla
Read(t) ==
    /\ pc[t] = "Read"
    /\ seen' = [seen EXCEPT ![t] = alice]
    /\ pc' = [pc EXCEPT ![t] = "Debit"]
    /\ UNCHANGED << alice, bob >>
```

Same guard, same updates, same frame. The translator did the bookkeeping you did by hand in chapter 06: a variable `pc` with one entry per process, one operator per label, a guard `pc[self] = "Read"` that says where the process is, an update that moves it to the next label, and an `UNCHANGED` list for everything the step leaves alone. The process-local variable `seen` became a function from processes to values, `seen = [self \in Transfers |-> 0]`, because each transfer has its own copy. When a process runs past its last statement, its `pc` becomes `"Done"`, a label nobody wrote.

:::fold Write something before opening: the translation has one action per label. Where does `self` come from, and what is it in TLC's trace?
`process transfer \in Transfers` declares one process per element of `Transfers`. The translator writes `transfer(self) == Read(self) \/ Debit(self) \/ Credit(self)` and puts `\E self \in Transfers : transfer(self)` into `Next`. So `self` is the process's own name: in the trace, `t1` or `t2`, exactly where your hand-written spec had `t`.
:::

The translation starts a run the way your hand-written `Init` did:

```tla
Init == (* Global variables *)
        /\ alice = Start
        /\ bob = 0
        (* Process transfer *)
        /\ seen = [self \in Transfers |-> 0]
        /\ pc = [self \in ProcSet |-> "Read"]
```

`ProcSet` is the set of every process name; here it is `Transfers` alone. Every process starts at its first label, and every process-local variable starts with one entry per process. Think of the translator as a clerk with no opinions. It writes down, in TLA+, exactly the steps your labels mark, and it adds two things of its own: the label `"Done"` and the disjunct below. Everything else in the block you could have written yourself, and in chapter 06 you did.

Then the one line you did not write:

```tla
(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
```

The rest of the definition, in the file, is `/\ UNCHANGED vars`. Once every process is done, `Terminating` is a step that changes nothing, and it is a disjunct of `Next`. TLC's deadlock check asks one question of each state: is there any `Next` step out of it? In the final state of the hand-written spec there is none, so TLC reports a deadlock. In the uncapped translation, `Terminating` is that step.

Now the capped run. Here is its `Credit`, translated:

```tla
Credit(self) == /\ pc[self] = "Credit"
                /\ bob + Amount <= Cap
                /\ bob' = bob + Amount
                /\ pc' = [pc EXCEPT ![self] = "Done"]
                /\ UNCHANGED << alice, seen >>
```

The `await` became one more conjunct (07-03 has the rest of that story). While it is false, `Credit` is not a step at all. In the capped run's last state, one transfer is `"Done"`, the other is at `"Credit"` with one `Amount` already on Bob's card, and no `Read`, `Debit` or `Credit` is possible. `Terminating` is not possible either: its guard asks every process, and one of them answers `"Credit"`. No step at all, so TLC reports a deadlock.

:::math src=chapters/07-pluscal/specs/BankTransferPlusCal.tla
The two specs allow exactly the same behaviors. `Spec == Init /\ [][Next]_vars` already permits steps that leave `vars` unchanged, so a disjunct that is itself such a step adds no behavior. In both specs, a run ends by repeating its final state forever (chapter 01). Deadlock is not part of the logic: it is a report TLC produces about states with no `Next` successor.
:::

:::tlc src=chapters/07-pluscal/specs/BankTransferByHand.cfg
TLC checks for deadlock unless the cfg says `CHECK_DEADLOCK FALSE`. A hand-written pc spec whose processes all finish therefore deadlocks at the end, and the honest fixes are a `Finished` disjunct or the switch with a reason. The PlusCal translator adds the disjunct for you, guarded so that it fires only when every process is done.
:::

That guard is what keeps the report useful. A transfer stuck halfway, waiting for something that never happens, is not `"Done"`, so `Terminating` is not enabled there and TLC still reports the deadlock. The capped transfer is exactly that case. `CHECK_DEADLOCK FALSE` would have hidden it, together with the normal end.

You can see why the guard matters by imagining it gone. Suppose the translator added a do-nothing step to every state, unguarded. No state would ever lack a successor, and TLC's deadlock check would never fire again, for any PlusCal model you ever wrote. It would be `CHECK_DEADLOCK FALSE` in disguise. The guard limits the exemption to exactly the state you meant: everybody finished.

:::fold Write something before opening: below `Spec`, the translator also wrote a definition called `Termination`. Your cfg does not mention it. Did TLC check it?
No. TLC checks what the cfg names: here `INVARIANT TypeOK`, plus deadlock. `Termination` starts with `<>`, read "eventually": it says every run eventually reaches a state where every process is done. That is a claim about whole behaviors, not about one state at a time, and checking it needs a `PROPERTY` line and, as chapters 09 and 10 show, fairness. A definition in a module is a sentence nobody has asked TLC to test yet.
:::

:::fold Write something before opening: if the two specs are the same, why does the course make you read the translation at all?
Because the translation is the spec. TLC never sees your algorithm; it sees the TLA+ below it. When a trace surprises you, the action names in it are label names, and the variables are the translation's, `pc` included. And when the translator does something you did not intend (07-02 has an example), the only place you can see it is the translation.
:::

Now check something that matters. `BankTransferPlusCal.money.cfg` adds `MoneyConserved`: once both transfers are done, Alice and Bob hold `Start = 10` between them.

```sh
./tla check chapters/07-pluscal/specs/BankTransferPlusCal.money.cfg
```

TLC finds the lost update from chapter 06, with a trace of {{fact 07-pluscal/specs/BankTransferPlusCal.money trace_states}} states. Read it: both transfers read Alice's balance before either writes it back, so one debit vanishes while Bob is still credited twice. Same bug, less typing.

:::did-not-show
TLC checked one model: two transfers, `Start = 10`, `Amount = 3`, and `Cap = 5` in the capped version. It compared two specs by their counts and verdicts, which is evidence that they match, not a check that every step matches; the Warm-up does that check with an action property. Nothing here models a database, a lock, or a transfer that fails halfway.
:::

## IN YOUR EDITOR

The specs are in `chapters/07-pluscal/specs/`. Check this lesson's exercises with:

```sh
./tla check 07-01
```

`./tla check` translates the algorithm before every run. When you run it on a starter or on your own file, it rewrites the translation block in that file, so the TLA+ below the algorithm always matches the algorithm above it. Never edit between `\* BEGIN TRANSLATION` and `\* END TRANSLATION`: your edit would be overwritten on the next run. If the translator rejects the algorithm, `./tla` stops with its message before SANY runs. When the block already matched, the run's first line says `PlusCal translated (translation up to date)`.

The PlusCal transfer, with every action and the witness:

{{output 07-pluscal/specs/BankTransferPlusCal}}

## PRACTICE

**Warm-up.** Two petty-cash clerks, written by hand and in PlusCal. Write the PlusCal step that matches the hand-written one exactly. The course checks it with an action property: every step your algorithm takes must be a step the hand-written spec allows.

**Core.** An expense claim that is never paid, although its algorithm reads like the story and its translation has `Terminating`. Predict what TLC says, read the translation to find out why, and fix the clerk.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 07-01, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "07-01 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 07-01-a
q: What does the PlusCal translator add to Next that a hand-written pc spec usually lacks, and why?
a: A Terminating disjunct: once every process's pc is "Done", a step that changes nothing. It gives the final state a successor, so TLC does not report the normal end as a deadlock.
```

```card
id: 07-01-b
q: Does the Terminating disjunct change which behaviors the spec allows?
a: No. [Next]_vars already allows steps that change nothing. It changes only what TLC's deadlock check sees, and only in states where every process is done.
```
