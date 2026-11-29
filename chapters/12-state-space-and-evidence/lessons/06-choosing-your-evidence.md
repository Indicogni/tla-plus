---
id: 12-06
title: Choosing your evidence
minutes: 43
track: core
lab: none
recall: [12-05-a, 11-05-b, 10-04-b]
skills: [evidence]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 12-05 on the induction check, and two cards from chapters 10 and 11 that put an AI summary next to a TLC result. This lesson is about matching a claim to the evidence that can carry it, and those two cards were the same question in miniature.

## COMMIT

`specs/proofs/HourClock.tla` is a clock that shows only the hour. `specs/proofs/HourClockProof.tla` next to it is a short proof, written for TLAPS, the TLA+ proof system, that every behavior of the clock satisfies `TypeOK` in every state. The course ships a cfg for the proof module too.

```commit
id: a
kind: choice
prompt: What does ./tla report for HourClockProof.cfg?
choice: x | A pass: TLC checks the proof's steps. | misc=tlc-checks-proofs
choice: y | A parse error: the proof needs a module that only TLAPS ships. | correct
choice: z | A pass: TLC skips the proof steps and checks TypeOK on the clock, as for HourClock.cfg. | misc=tlc-reads-any-module
feedback: x | TLC does not check proofs. It ignores proof steps it can read and cannot read this module at all: the proof uses `PTL`, which is defined in the module TLAPS, and that module comes with the proof system, not with TLC.
feedback: z | TLC does skip proof steps in a module it can read, and HourClock.cfg does pass. But this module extends TLAPS, a module that only the proof system ships, so SANY stops before any state is computed.
```

`specs/apalache/BankTransferTyped.tla` moves money between two accounts in two steps, a debit and then a credit. `MoneyConserved` says the two balances plus the money in flight always add up to the opening total. Here is a claim you would like to make in a design review: "`MoneyConserved` holds for every opening balance and every transfer limit."

```commit
id: b
kind: choice
prompt: Which evidence can support the claim "MoneyConserved holds for every opening balance and every transfer limit" as worded?
choice: x | TLC breadth-first search of the model with an opening balance of two and a limit of two, every action firing and the witness reached. | misc=tlc-proved-it
choice: y | Apalache, checking every behavior of up to ten steps, with the opening balance and the limit left open instead of fixed. | misc=bounded-is-unbounded
choice: z | A TLAPS proof, checked by the prover, of `Spec => []MoneyConserved` through an inductive invariant, with the constants left open. | correct
choice: w | Simulation with a large opening balance and a million random behaviors, every one of which kept the money conserved. | misc=simulation-is-exhaustive
feedback: x | That covers every reachable state of one model. "Every opening balance" is infinitely many models.
feedback: y | Apalache is symbolic, so it can leave some values open, but it bounds the length of behaviors. A violation on step eleven is outside its claim.
feedback: w | Simulation samples behaviors and cannot say what it missed. It can find a counterexample; it cannot support "every".
```

## LAB

```sh
./tla check chapters/12-state-space-and-evidence/specs/proofs/HourClockProof.cfg
./tla check chapters/12-state-space-and-evidence/specs/proofs/HourClock.cfg
./tla check chapters/12-state-space-and-evidence/specs/apalache/BankTransferTyped.cfg
```

:::expected 12-state-space-and-evidence/specs/proofs/HourClockProof

:::expected 12-state-space-and-evidence/specs/proofs/HourClock

:::reveal a
A parse error: SANY cannot find the module `TLAPS`. That is what the cfg expects, and it is all `./tla` can say about the proof. Whether the proof is accepted is a question for TLAPS, which this course does not run.
:::

:::reveal b
Of these four options, only the proof can carry "every opening balance and every limit", and only a proof of the shape 12-05 taught: `Init => Inv`, `Inv /\ [Next]_vars => Inv'` and `Inv => MoneyConserved`, every step accepted by the prover, for every value of the constants that the module's `ASSUME` allows. A proof of the last implication alone says nothing about the behaviors. Each of the other options can carry a narrower claim, and the evidence table below says which.
:::

## REASON

If you picked the TLC run, you are in the habit this chapter has been building, and it is a good habit: run the model, read the numbers. This lesson adds the last question: for the claim I want to make, which kind of evidence is even able to support it?

:::lying
`HourClockProof.cfg` stops with "cannot find module TLAPS". It looks as if the proof is broken. Predict what the message really tells you before you open the fold.
:::

:::fold Write something before opening: is the proof broken?
The message says nothing about the proof. It says the TLA+ parser bundled with TLC cannot find a module that ships with TLAPS. Install TLAPS and the module is there; whether the proof steps then go through is the prover's verdict. A tool that cannot read your evidence has not refuted it. It has not checked it either.
:::

Here is the evidence table. Every `:::did-not-show` box draws on it.

| Method | What it covers | Bound it leaves |
|---|---|---|
| TLC BFS | every reachable state of one finite model | constants, constraints, symmetry |
| TLC simulation | sampled behaviors | coverage (unknown) |
| Apalache | symbolic, bounded | behavior length, data types |
| TLAPS | unbounded proof of what is stated | none in the claim, but high effort and the spec may still be wrong |
| Trace validation | observed runs conform to the spec | only the runs and logged variables observed |

Read each row as a sentence: "this method covers X, and leaves Y unchecked". Every claim you write should be able to name its row. A TLC claim also names any view whose soundness you argued, and the fingerprint estimate of 12-01. The Apalache row is its bounded run: it considers only behaviors up to its length, and only values of the types its `@type` annotations declare. Its one-step induction check of 12-05 (`--init=IndInv --length=1`) depends on no length, and leaves only the constants it was given.

Start with the proof. It has the shape 12-05 taught you.

```tla src=chapters/12-state-space-and-evidence/specs/proofs/HourClockProof.tla
LEMMA InitTyped == Init => TypeOK
  BY DEF Init, TypeOK
```

```tla src=chapters/12-state-space-and-evidence/specs/proofs/HourClockProof.tla
LEMMA StepTyped == TypeOK /\ [Next]_hour => TypeOK'
  BY DEF TypeOK, Next, Tick
```

```tla src=chapters/12-state-space-and-evidence/specs/proofs/HourClockProof.tla
THEOREM AlwaysTyped == Spec => []TypeOK
  BY InitTyped, StepTyped, PTL DEF Spec
```

The first lemma is the base case, the second is the induction step, and the theorem puts them together with `PTL`, a back-end decision procedure for propositional temporal logic. `StepTyped` is exactly the one-step check of 12-05, stated as a theorem. Here TLC could check the same {{fact 12-state-space-and-evidence/specs/proofs/HourClock distinct}} states, because the clock has no open constants; a proof pays off when constants or types are unbounded.

:::math src=chapters/12-state-space-and-evidence/specs/proofs/HourClockProof.tla
A TLAPS proof is checked step by step by back-end provers. When every step is accepted, and no step is omitted, the theorem holds for every behavior of the spec and every value of its constants that satisfies the module's `ASSUME`, assuming the provers are sound. "What is stated" is the theorem: here `Spec => []TypeOK`, and nothing about whether the clock shows the right time.
:::

<!-- lint-allow: proves reason=describes what the TLAPS row of the evidence table means (12-06, AUDIT-LOG) -->
So a proof leaves no bound in its claim, and it costs a great deal. It proves exactly the theorem you wrote, about exactly the spec you wrote. If the spec abstracts away the bug, or the theorem is weaker than the requirement, the proof is perfect and the system is still wrong.

:::fold Write something before opening: change `Tick` to a clock that never moves, `hour' = hour`. Which of the three statements in the proof stop being true?
None of them. The initial hour is still in range, and a step that leaves it alone keeps it in range, so both lemmas and the theorem stay true of the stopped clock. A typing theorem cannot tell a working clock from a broken one: the theorem you wrote is the whole claim, and that is what "what is stated" means in the TLAPS row. To catch the stopped clock you need a property that says the hour keeps changing, and the fairness that makes a working clock satisfy it.
:::

:::fold Write something before opening: the Warm-up asks you to run the induction step for MoneyConserved with TLC before anyone writes a proof. Why do that first?
If `MoneyConserved` is not inductive, its induction step is false and the prover will fail, with a message far harder to read than TLC's. `MoneyConserved` can still be proved, through a stronger invariant; the Warm-up finds it. TLC prints a two-state counterexample to induction in a second, and it tells you which conjunct the proof is missing.
:::

Apalache sits between TLC and TLAPS. It translates the spec and a bounded number of steps into constraints for an SMT solver, so it can reason about whole sets of values at once instead of enumerating them. It needs the type of every variable and constant: the `@type` comments in `BankTransferTyped.tla`, which TLC reads as comments.

```tla src=chapters/12-state-space-and-evidence/specs/apalache/BankTransferTyped.tla
VARIABLES
    \* @type: Str -> Int;
    balance,    \* balance[a]: money in account a
    \* @type: Int;
    inFlight,   \* money debited and not yet credited
    \* @type: Str;
    payee       \* the account the money in flight is going to, or "none"
```

A bounded Apalache run on this module looks like this. `ConstInit` gives it the constants that the TLC cfg gives TLC.

```sh
apalache-mc check --cinit=ConstInit --inv=MoneyConserved --length=10 BankTransferTyped.tla
```

Apalache and TLAPS are optional tools: the course's checks do not run them. Output not shown: run it yourself, or see the optional-tools workflow. What the course does run is TLC on the same module, `BankTransferTyped.cfg`, which finds no violation of `MoneyConserved` or `NoOverdraft` in {{fact 12-state-space-and-evidence/specs/apalache/BankTransferTyped distinct}} distinct states, with both actions firing and the witness reached.

The last row, trace validation, is chapter 14: it checks logs of real runs against the spec, and it is the only row that touches the code.

Try the table on three sentences about the bank. "No transfer overdraws an account", from a cfg with an opening balance of two: TLC BFS, bounded by those constants. "No overdraft in ten thousand random transfers": simulation, bounded by coverage nobody can measure. "No overdraft for any balance, proved": TLAPS, bounded by what the theorem states, and honest only if the proof was checked, which in this course it is not.

None of these rows is "the best". A strong review packet can combine three: an exhaustive TLC run of small models, a simulation or bounded run of larger ones, and, for the one invariant everything depends on, an induction check, then perhaps a proof.

:::did-not-show
TLC checked the hour clock's {{fact 12-state-space-and-evidence/specs/proofs/HourClock distinct}} states and one money model with an opening balance of two and a transfer limit of two. The TLAPS proof and the Apalache commands are inputs only: the course has not run them, and makes no claim about their output. No row of the table checks that a spec describes the system you meant.
:::

## IN YOUR EDITOR

Check this lesson's exercises with:

```sh
./tla check 12-06
```

## PRACTICE

**Warm-up.** Before anyone tries to prove `MoneyConserved`, run the induction step with TLC, read the counterexample, and add the conjunct the proof would need.

**Core.** A teammate's bounded check of a help desk's ticket numbers is "deep enough for any real bug". Make it deep enough for this one, and say which row of the table the teammate's run belongs to.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 12-06, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "12-06 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 12-06-a
q: For each of TLC breadth-first search, simulation, Apalache and TLAPS, name the bound it leaves.
a: BFS: the constants, constraints and symmetry of one finite model. Simulation: coverage, which is unknown. Apalache: for a bounded run, behavior length and any constants it fixes; for a one-step induction check, only the constants it fixes. TLAPS: none in the claim, but only what the theorem states, about the spec as written.
```

```card
id: 12-06-b
q: An AI summary says "Apalache found no violation with length 10, so MoneyConserved holds." Is it accurate?
a: No. A bounded symbolic run covers behaviors of at most ten steps. It says nothing about longer behaviors; an induction check or a proof is needed for "holds".
```
