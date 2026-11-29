<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Rubric: six skills, scored by you

This rubric scores the essentials capstone against the six durable skills the course trains. They are the parts of the work that stay useful when the tool changes: a reviewer who has them reads any spec, from any author, better.

Nobody checks your scores. That is why the rubric asks for evidence rather than feelings.

## How to score

1. Open your files. Score one skill at a time.
2. For each score, write a **pointer** in `SCORECARD.md`: a file and the operator or heading that shows it (names survive edits; line numbers do not), or a command and the line of its output. A score without a pointer is 0. "I know it works" is not a pointer.
3. Read the **caps** under each skill. If one applies, your score for that skill cannot exceed it, whatever else is true.
4. Wait a day and score again, cold. Where the two scores differ, the lower one is usually right.
5. If your organisation allows it, swap scorecards with a colleague who has done the course and score each other. A second reader is the only check here that is not you.

**Done** means 2 or more on every skill, with no cap applied. **Strong** means done, with 3 on at least three skills. A 3 does not mean "more": six properties are not better than three if three cover every bug you can think of.

## The levels, in one line each

<!-- lint-allow: number reason=the digits in this table are rubric scores from 0 to 3, not counts -->
| Score | Meaning |
|---|---|
| 0 | missing, or present only as a claim |
| 1 | started: the artefact exists, but the evidence that it means something does not |
| 2 | solid: the artefact exists, and a check you have seen fail backs each claim it makes |
| 3 | strong: the work also shows *why* the evidence is enough, or where it stops |

## intent: stating intent as properties

Can you say what the system must do, as formulas a machine can check, in words its owner would sign?

<!-- lint-allow: number reason=the digits in this table are rubric scores from 0 to 3, not counts -->
| Score | You can point to |
|---|---|
| 0 | no requirement beyond `TypeOK`, or "properties" that restate the actions (`Accept(t) => link'[pick[t]] = "used"`) |
| 1 | requirements in English and as formulas, but at least one has never been seen to fail |
| 2 | each property is an owner's sentence, stated over the variables rather than over how the actions are written; each is killed by a hand mutant; one liveness property |
| 3 | all of level 2, and the set is shown to be a team: for at least one property, a committed cfg in which a mutant passes every *other* property. At least one requirement is one an invariant could not state (an action property, or a `~>`) |

Caps: safety that is `TypeOK` alone scores 0. A property that no mutant kills caps intent at 1. A property whose English and formula say different things caps intent at 1.

Where to look: 03-05 (`TypeOK` is not a requirement), 09-01 and 09-02 (safety and liveness), 15-03 if you go further.

## abstraction: choosing the abstraction

Did you keep what bears on the sentences, and drop the rest on purpose?

<!-- lint-allow: number reason=the digits in this table are rubric scores from 0 to 3, not counts -->
| Score | You can point to |
|---|---|
| 0 | the spec mirrors the code (classes, fields, every endpoint), or tries to model the whole service |
| 1 | the spec is small, but its abstractions are not written down anywhere |
| 2 | every abstraction is a row in `DECISIONS.md` with the bug it could hide; every constant has a comment giving the cfg's values and why they are big enough; the module header says in a sentence what it leaves out |
| 3 | all of level 2, and at least one bound is argued, not asserted, in both directions: big enough (a witness that needs it, as "two tabs is the smallest number that can race" needs the race), and no bigger one needed (evidence that a bigger one finds nothing new, such as a committed run with a bigger bound, or a reason in `DECISIONS.md` why a bigger one cannot matter) |

Caps: no abstractions table caps abstraction at 1. A constant with no comment about its value caps it at 1. On the practice system, abstraction scores at most 1 unless you extended the model yourself (`practice/README.md`), because its abstraction was chosen for you.

Where to look: 01-01 to 01-04 (states, steps, a spec as a filter), 03-04 (what the numbers say about a model), 06-03 (atomicity is a choice).

## hostile-env: modelling a hostile environment

Does the model let the world do its worst, and only assume what something real provides?

<!-- lint-allow: number reason=the digits in this table are rubric scores from 0 to 3, not counts -->
| Score | You can point to |
|---|---|
| 0 | a polite world: every message arrives once and in order, nothing expires, every user clicks once |
| 1 | some hostility, but mixed into the system's own actions, or waved away ("restarts are rare") |
| 2 | each relevant misbehaviour (loss, repeat, reordering, expiry, a second user, a crash) is its own action or falls out of the model's shape, and `DECISIONS.md` says which; no fairness on an environment action unless a named mechanism really provides it (a clock, a retry timer), and loss, crashes and users' clicks are never fair; each fairness assumption is tied to a real mechanism |
| 3 | all of level 2, and each fairness assumption is shown to be load-bearing (a committed cfg without it fails), and `DECISIONS.md` names what breaks if the mechanism behind it fails |

Caps: fairness on loss, a crash or a user's click caps hostile-env at 1, whatever the reason given. Fairness on any other environment action without a named mechanism caps it at 1. Strong fairness on everything caps it at 1.

Where to look: 06-01 to 06-04 (interleaving), 08-01 and 08-02 (the network is a set; loss and duplication), 10-03 to 10-05 (strong fairness; fairness hides bugs; where it comes from).

## evidence: knowing what a piece of evidence covers

Can you say exactly what a passing check tells you, and what it does not?

<!-- lint-allow: number reason=the digits in this table are rubric scores from 0 to 3, not counts -->
| Score | You can point to |
|---|---|
| 0 | "TLC passed", with no cfg named, no witness and no coverage |
| 1 | passing cfgs with coverage, but witnesses that are true at the start or after one step |
| 2 | every passing cfg has `@coverage: all` and a witness that needs the real work; every claim in `MEMO.md` points to a cfg with an `@expect`; `DECISIONS.md` lists what is not verified |
| 3 | all of level 2, and the memo states its result as the long, true sentence (the model, its constants, every action fired, every witness reached, "no violation found"), and the not-verified list names a bug that could still ship |

<!-- lint-allow: proves reason=the cap lists the banned claim words so that learners can search their memo for them (capstone essentials, AUDIT-LOG) -->
Caps: `CHECK_DEADLOCK FALSE` without a reason about the system caps evidence at 1. A `CONSTRAINT` without the witnesses rerun under it caps it at 1. "Proves", "guarantees", "verified correct", "exactly-once" or "bug-free" in the memo caps it at 1.

Where to look: 03-03 to 03-05 (breaking it on purpose, the numbers, the check you did not configure), 09-05 (deadlock, termination, liveness), 15-05 (checks that pass while looking at less).

## counterexamples: reading counterexamples

Can you read a trace and say what went wrong, in words that are true of the system and not of TLC's search order?

<!-- lint-allow: number reason=the digits in this table are rubric scores from 0 to 3, not counts -->
| Score | You can point to |
|---|---|
| 0 | no trace read end to end |
| 1 | you can name which property failed, but not the mechanism |
| 2 | for each mutant, `PROPERTIES.md` or the memo says in a sentence what its trace shows, in terms that hold for every shortest trace ("both tabs read the row before either writes it", not "tab `a` went first") |
| 3 | all of level 2, and you explained how one liveness counterexample ends (it loops back to an earlier state, or it stutters forever because nothing was obliged to act) and which fairness assumption would have ruled it out, or you turned one counterexample into a test or a design change and recorded which |

Caps: a trace described by the order TLC happened to print, where another order is equally short, caps counterexamples at 1.

Where to look: 03-02 (your first counterexample), 06-01 and 06-02 (interleavings by hand), 09-03 (why TLC shows you a lasso).

## acceptance: writing acceptance criteria an implementer cannot game

If someone else, human or agent, built this, could you tell whether they had?

<!-- lint-allow: number reason=the digits in this table are rubric scores from 0 to 3, not counts -->
| Score | You can point to |
|---|---|
| 0 | no `CONTRACT.md` |
| 1 | a contract that restates the spec in prose |
| 2 | a contract that names its files and who may change them, maps the interface to the spec's actions, lists the properties, gives acceptance as commands, and says what acceptance does not cover |
| 3 | all of level 2, and acceptance cannot be met by editing a check: the protected files are named, and witnesses and coverage are rerun on every change to them. You tried it: the AI step, or a colleague's attempt to game it, and `MEMO.md` records what the contract caught and what you tightened |

Caps: acceptance that an implementer can satisfy by editing a file they are allowed to change caps acceptance at 1.

Where to look: 14-05 (what a contract contains), 14-06 (three implementations, one contract), 15-05 (specification gaming).

## What the rubric cannot see

It cannot tell whether you chose a system worth specifying, or whether your owner's sentences are the ones your users care about. It cannot see a bug in an abstraction you never thought to write down. A 3 on every skill is a well-checked model of what you understood. The memo is where you say what that is worth.
