---
id: 03-01
title: One command
minutes: 42
track: essentials
lab: none
recall: [02-01-a, 02-03-a, 01-03-b]
skills: [intent, evidence]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards from earlier chapters: what a primed variable means, what `\/` (read "or") does inside an action, and why a behavior never ends. Rate each one honestly. If you work in the terminal, the same cards are in `drills/CARDS.md`.

## COMMIT

Here is this chapter's puzzle. You have a small jug that holds 3 cups (`Small = 3`) and a big jug that holds 7 (`Big = 7`). Neither has markings. You have a tap and a sink. A move is one of three things: fill a jug to the brim, empty it, or pour one jug into the other until the first is empty or the second is full. A recipe needs exactly 5 cups.

The whole puzzle, written in TLA+, is `specs/KitchenMeasures.tla`. Its configuration file asks TLC to check two claims in every state it can reach: `TypeOK` (each jug holds a whole number of cups that fits in it) and `EmptyOrFull` (after every move, at least one jug is empty or full).

```commit
id: a
kind: choice
prompt: You run ./tla check on KitchenMeasures.cfg, which asks only for TypeOK and EmptyOrFull. What does TLC report?
choice: x | No violation, and some counts of the states it explored. | correct
choice: y | The shortest way to get 5 cups, since that is what the puzzle is about. | misc=property-not-configured
choice: z | Nothing: it runs forever, because behaviors are infinite. | misc=graph-is-behaviors
feedback: y | TLC answers only the questions the cfg asks. This cfg never mentions 5 cups, so TLC never looks for them. You will ask that question in the next lesson.
feedback: z | Each behavior is infinite, but there are only finitely many states, and TLC visits each state once. Checking a claim in every reachable state covers every state of every behavior.
```

Now a slip of the keyboard. A teammate's copy, `specs/TypoKitchen.tla`, is identical except that one line of `Next` says `FilBig` instead of `FillBig`.

```commit
id: b
kind: choice
prompt: Inside Next, a teammate typed FilBig instead of FillBig. Nothing called FilBig is defined. Who complains, and when?
choice: x | SANY, before TLC explores a single state. | correct
choice: y | TLC, which reports a violation when it reaches the bad line. | misc=confuses-error-violation
choice: z | Nobody. Next gains an option that is never true, and TLC quietly skips it. | misc=undefined-name-at-runtime
feedback: y | A violation means TLC found a state where one of your claims is false. A name that does not exist is not a claim about any state. It is a mistake in the text, and the parser catches it before any state exists.
feedback: z | Some languages let an unknown name slide until it runs. TLA+ does not. Every name must be defined before the module means anything at all, so the module is rejected.
```

## LAB

From the repository root, run the check on the working spec:

```sh
./tla check chapters/03-meet-tlc/specs/KitchenMeasures.cfg
```

:::expected 03-meet-tlc/specs/KitchenMeasures

:::reveal a
No violation. TLC found {{fact 03-meet-tlc/specs/KitchenMeasures distinct}} distinct states and checked both claims in each one. The two extra lines come from `./tla`, not from TLC: every action fired at least once, and a state with five cups is reachable. Lesson 03-03 explains why the course insists on both.
:::

Now run the teammate's copy:

```sh
./tla check chapters/03-meet-tlc/specs/TypoKitchen.cfg
```

:::expected 03-meet-tlc/specs/TypoKitchen

:::reveal b
SANY rejects the module with "Unknown operator", and gives the line and column of the slip. TLC never starts. The verdict line says "expected outcome met" because this cfg was written to show a parse error: its header says `@expect: parse-error FilBig`.
:::

## REASON

If you picked the shortest recipe, you gave TLC credit for knowing what you want. It does not. If you picked "runs forever", you mixed up behaviors and states. Both mistakes come from one picture of TLC as a program that runs your system. It is something stranger, and to see it we need to pull apart the one command you typed.

`./tla check` runs two programs on two inputs. The inputs are the module and the cfg; the programs are SANY, then TLC. Take the pieces in the order they meet your text.

:::fold Write something before opening: the module never says Small = 3. So where does the 3 come from?
From the cfg. `KitchenMeasures.tla` declares `Small` and `Big` as `CONSTANTS`: names with no value. The module describes the puzzle for every pair of jug sizes at once. The cfg line `CONSTANTS Small = 3  Big = 7` picks one pair, and TLC checks only that one.
:::

**SANY** is the parser and semantic checker. It reads the module and checks that it is well formed: every name is defined, every operator gets the right number of arguments, and every expression sits at a level that makes sense (you cannot prime something that is already primed, for instance). SANY never computes a state. That is why the typo is caught before anything runs: `FilBig` is not a false claim, it is a word with no meaning.

**The cfg** is the half of the question the module leaves open. Here it is, minus the header comments:

```cfg
SPECIFICATION Spec
CONSTANTS Small = 3  Big = 7
INVARIANT TypeOK
INVARIANT EmptyOrFull
```

Line by line: which formula is the system, what the constants are, and which claims to check. An *invariant* is a claim about a single state that should be true in every state the system can reach. `INVARIANT` is the cfg's way of asking "check this one too".

A module can also say what it needs from the cfg. `ASSUME` states a fact about the constants, and TLC checks it before it computes a single state. This chapter's thermostat, which 03-04 and 03-05 use, says `ASSUME Band \in 1..Target`: the band is a whole number from 1 up to the target (`\in` is read "is an element of"). `specs/Thermostat.assume.cfg` gives it `Band = 0`, and TLC stops at once instead of checking a thermostat with no band:

{{output 03-meet-tlc/specs/Thermostat.assume}}

No cfg line asks for that check. TLC checks every `ASSUME` in the module, always.

**TLC** is the model checker. It computes every initial state, then every state one step away, then every state one step from those, and so on, until no step leads anywhere new. In each new state it evaluates every invariant the cfg names.

:::fold Write something before opening: a behavior is an infinite sequence of states. How can TLC check every behavior in a finite time?
Every state of every behavior is a reachable state, and there are only finitely many reachable states here. If an invariant holds in each of them, it holds in every state of every behavior, however long. TLC never walks a behavior to its end. It walks the graph of states, which is finite.
:::

:::math src=chapters/03-meet-tlc/specs/KitchenMeasures.tla
An invariant `I` holds for a spec when `I` is true in every state of every behavior the spec allows. Each state of such a behavior is reachable from an initial state by steps of `Next`, so checking `I` in every reachable state is the same as checking it in every behavior.
:::

:::tlc src=chapters/03-meet-tlc/specs/KitchenMeasures.cfg
TLC stores each distinct state once. When a step leads to a state it has already seen, it does not explore from there again. That is why it finishes on a finite model even though the behaviors are infinite.
:::

One more line in the cfg deserves a second look: `SPECIFICATION Spec`. The module defines

```tla
Spec == Init /\ [][Next]_vars
```

Read it as "start in a state where `Init` holds, and then always (`[]`) take a `Next` step or a step that changes none of `vars`". That is the shape every spec in this course will have. Chapter 04 unpacks it piece by piece. For now, notice that you could also name the two halves directly:

```cfg
INIT Init
NEXT Next
```

`specs/KitchenMeasures.initnext.cfg` does exactly that, and TLC reports the same {{fact 03-meet-tlc/specs/KitchenMeasures.initnext distinct}} distinct states. The course writes `SPECIFICATION Spec` anyway, because later chapters add to `Spec` (fairness, in chapter 10) and the cfg must point at the whole formula, not its parts.

:::did-not-show
TLC explored every reachable state of one model: `Small = 3` and `Big = 7`. It said nothing about other jug sizes, about water spilt or poured by eye, about how long a move takes, or about a real kitchen. It checked only the two invariants the cfg names, and nothing about 5 cups. The evidence table on the reference page lists what each kind of check covers.
:::

## IN YOUR EDITOR

The spec is `chapters/03-meet-tlc/specs/KitchenMeasures.tla`. One command checks every exercise of this lesson:

```sh
./tla check 03-01
```

The passing spec on its own prints:

{{output 03-meet-tlc/specs/KitchenMeasures}}

Read it one line at a time. The first line names what was checked and under which constants. "parse ok" is SANY's verdict. "model check" is TLC's, in one sentence with its counts. "expected outcome met" compares that verdict with what the cfg said would happen. The coverage and witness lines are `./tla`'s own checks, explained in 03-03. In your terminal one more line follows, `raw log:` and a path under `.tla-out/`. `./tla` always keeps TLC's raw log: when a summary surprises you, the raw log is the evidence.

Where does "expected" come from? Every cfg in this course opens with a few comment lines that `./tla` reads and TLC ignores:

```cfg
\* @expect: pass
\* @witness: FiveCups
\* @coverage: all
```

`@expect` is the outcome the author predicted before running: `pass`, a named violation, a parse error, and so on. A check whose outcome nobody predicted is a check nobody can be surprised by, so the course writes the prediction down. When you meet a starter cfg in an exercise, it also has a `@goal` line: the outcome once you have filled the gaps. `./tla` compares the run with `@expect` while gaps remain and with `@goal` after.

When a check does not do what you expected, read in this order: the first line that is not "ok" in spirit (a parse error, an unexpected verdict), then the trace if there is one, then the raw log. Resist the urge to edit until you can say in one sentence what TLC saw.

## PRACTICE

**Warm-up.** The cfg has lost its constants. TLC refuses to start; give it what it needs.

**Core.** One of the six moves is missing, and one line of the output says which. Write it.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 03-01. Write about the spec you finished in the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "03-01 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 03-01-a
q: What does SANY check, and what does it never do?
a: It checks that the module is well formed, with every name defined and used correctly. It never computes a state.
```

```card
id: 03-01-b
q: Name three things a cfg tells TLC that the module does not.
a: The values of the constants, which formula is the system (SPECIFICATION, or INIT and NEXT), and which invariants to check.
```
