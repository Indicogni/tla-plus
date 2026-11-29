<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP2 twin · The testing lab

**Tier:** twin. **Time:** about 60 minutes. Graded by `./tla check --checkpoint 2 --twin`. No AI for this one: write the spec and the property yourself.

## The requirement

A clinic sends blood samples to a testing lab and talks to it over a network. The network loses messages, delivers some of them more than once, and delivers them in any order. Model it as a set of messages that are never removed: a message that has been sent can be received again later, or never.

Each sample starts as new. The clinic sends a test request for a new sample and then waits for its result. A technician whose bench is empty can receive a test request, put that sample on the bench and take one test kit from the cupboard. The lab keeps a record of who claimed each sample. A test request for a sample that someone has already claimed is ignored, however many times it arrives. Once the technician has finished the test on the bench, they send a result message that names the sample and the technician, and their bench is empty again. The clinic records a sample as reported when it receives a result for that sample. The clinic knows only what reaches it over the network.

The cupboard starts with one kit per sample. Nothing else uses a kit.

The lab manager's requirement, which you write as `Safety`: **every claimed sample took exactly one kit from the cupboard and no kit left for any other reason, a claimed sample is never dropped, and nothing is reported before its test is finished.** Turning that sentence into a formula over the five variables is your job.

The skeleton gives you the constants, the variables, the set `Messages`, `TypeOK`, the witness `ReportedWhileBusy`, and the four action names with their parameters. You write everything else: `Init`, the four action bodies, `Next`, `Spec`, and `Safety` in `LabSamplesProps.tla`. Do not rename anything.

The skeleton's first run stops with a TLC error, as the primary's does.

## Required interface

| Item | Value |
|---|---|
| Module | `LabSamples` (in `LabSamples.tla`) |
| CONSTANTS | `Samples` (the grader uses `{s1, s2}`), `Techs` (`{t1, t2}`), `Nobody` (a model value) |
| VARIABLES | `wire`, `chart`, `tech`, `bench`, `kits` |
| Supplied | `Messages`, `vars`, `TypeOK`, `ReportedWhileBusy` |
| You write | `Init`, `Next`, `Spec` |
| Actions you write | `Request(s)`, `Claim(t, s)`, `Finish(t)`, `Record(s)` |
| Property (`LabSamplesProps.tla`) | `Safety`, a state predicate |

## What the grader checks

1. Every name in the table exists.
2. The supplied `LabSamples.cfg` passes on your spec, with every action firing and `ReportedWhileBusy` reached.
3. Hidden checks hold on your spec: about the kits, the benches, what the clinic may believe, how the network, the lab's record and the clinic's chart may change from one state to the next, and that the system stops only when every sample is reported.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: every sample reported; both technicians busy at once; one technician who has claimed both samples, one after the other; and a reported sample whose test request could still be received again, at a moment when some bench is empty and the other sample has been requested but not yet claimed.
6. Your `Safety` holds on the reference spec, and is violated by every hand mutant and every systematic mutant that the reference property catches. A hand mutant that survives is named, with the lesson to revisit.

The grader does not run `LabSamplesProps.cfg`. It checks your `Safety` on your own spec with three samples, and `./tla check checkpoints/CP2-after-08/spec/twin` runs it alongside `LabSamples.cfg`.

A pass means TLC found no violation in these models, with two samples and two technicians. It says nothing about larger sizes. One sentence of the requirement is yours alone to check: the clinic knows only what reaches it. A `Record` that reads the lab's variables to learn what the result message says, that the sample was claimed and is no longer on anyone's bench, can reach exactly the same states, so no check on states can tell the difference. Read your `Record` once more with that in mind.

Run it from the repository root:

```sh
./tla check --checkpoint 2 --twin
```

The checkpoint has no hints: it measures what you can do alone. If it does not pass, revisit the lessons the grader names.
