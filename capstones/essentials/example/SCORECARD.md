<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Scorecard: password reset links

Scored against `capstones/essentials/RUBRIC.md` with the files open. Paths are relative to `capstones/essentials/example/`. The first pass is kept, because the drop from it is the useful part.

## First pass

Scored when the spec, properties and safety cfg passed, before the mutants and the contract existed.

<!-- lint-allow: number reason=the digits in this table are rubric scores from 0 to 3, not counts -->
| Skill | Score | Pointer | Cap that applied |
|---|---|---|---|
| intent | 1 | `ResetLinksProps.tla`: three safety properties in English and formula | none had been seen to fail: "a property that no mutant kills caps intent at 1" |
| abstraction | 2 | `ResetLinks.tla`, module header and constant comments; `DECISIONS.md`, "Abstractions" | none |
| hostile-env | 1 | `Deliver(n)`, `Expire(n)` and two tabs in `ResetLinks.tla` | the first `LiveSpec` had weak fairness on `Deliver` too, with no reason: fairness on an environment action |
| evidence | 1 | `ResetLinksProps.cfg` passed with full coverage | the first witness was `issued = MaxLinks`, which two `Request` steps reach with no reset at all: a witness that does not need the real work |
| counterexamples | 0 | no trace read yet | |
| acceptance | 0 | no `CONTRACT.md` | |

Not done. Three skills under 2, and the caps say why. The fixes were the next three steps of the brief: mutants, then fairness, then the contract.

## Final

<!-- lint-allow: number reason=the digits in this table are rubric scores from 0 to 3, not counts -->
| Skill | Score | Pointer | Caps checked | To raise it |
|---|---|---|---|---|
| intent | 3 | `PROPERTIES.md`, "Properties": four owner's sentences, each with a killing mutant; `MCAcceptStaleLinks.others.cfg` and `.others.live.cfg`: mutant 3 passes every property but `OnlyLiveLinksWork`; `OnlyLiveLinksWork` is an action property | `TypeOK` is not the only safety; every property has a mutant; English and formula agree | |
| abstraction | 2 | `DECISIONS.md`, "Abstractions" and "Bounds"; constant comments in `ResetLinks.tla` | none apply | the bounds are argued by the mutants and witnesses that need them, but "nothing new at three tabs" is only an expectation: commit a `MaxLinks = 3`, three-tab cfg and compare |
| hostile-env | 3 | `DECISIONS.md`, "The environment" and "Fairness"; `ResetLinksProps.nofair.live.cfg` fails without the one fairness assumption; `DECISIONS.md`, "Fairness", the column "What breaks if that mechanism fails" | no fairness on mail, users or tabs; the one environment action with fairness, `Expire`, names its mechanism (the server's clock); no strong fairness | |
| evidence | 3 | `ResetLinksProps.cfg`: `@coverage: all`, witnesses `NewestLinkWorks` and `RaceHandled`, each argued in `PROPERTIES.md`, "Witnesses"; `MEMO.md`, "What the result means"; `DECISIONS.md`, "What is not verified" | deadlock checking on, with the reason in `DECISIONS.md`; no `CONSTRAINT` (`DECISIONS.md`, "Constraints"); no "proves" | |
| counterexamples | 3 | `PROPERTIES.md`, last column and its notes: each trace described in terms that hold for every shortest trace, with the reasoning; `CONTRACT.md`, "Acceptance": three tests derived from counterexamples | no description relies on TLC's tie-break | |
| acceptance | 3 | `CONTRACT.md`: files and owners, interface mapped to actions, acceptance as commands and tests, what acceptance does not cover; step 3 of "Acceptance" reruns witnesses and coverage on every change to a protected file; `MEMO.md`, "The AI step": what the contract caught and the line it added | protected files named, including `CONSTRAINT` lines and witness lines; an implementer cannot pass by editing a file they own | |

Done: yes. Strong: yes (3 on five skills).

## Why abstraction is a 2 and not a 3

Both bounds are argued: `MaxLinks = 2` is the smallest at which `MCKeepOldLinks` can fail at all, and `RaceHandled` needs both tabs. Each shows its bound is big enough to exhibit the behavior it is there for. The rubric's 3 also asks for the other half: a committed run with a bigger bound, or a reason in `DECISIONS.md` why a bigger one cannot matter. `DECISIONS.md` says it expects nothing new from three tabs, admits it has not run them, and has no reason why a third tab cannot matter. An expectation is not an argument. Scoring it as a 3 would be the squint the capstone's README warns about.

## What the 3 on acceptance does not mean

It means the contract cannot be gamed by editing a check, and that this was tested. It does not mean the code has been checked against the spec. An implementer who wrote a racy handler and left every cfg alone would pass the first acceptance check, and might pass the sampled two-tab test on a lucky day. `CONTRACT.md` says so under "Acceptance". Checking the code's own logs against the spec is chapter 14's trace validation, beyond the essentials track.
