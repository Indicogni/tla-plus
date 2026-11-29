<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 11-gate-twin · The two-phase save

**Tier:** twin. **Time:** about 60 minutes. Graded by `./tla check --gate 11 --twin`. No AI for this one: write the spec, the property and the mapping yourself.

## The requirement

An editor saves a document through a journal file, so that a save is never half done. A save takes two phases. In phase one the contents the user asked to save are written to the journal, which now exists and is marked committed, and the request is done. In phase two a committed journal is applied: its contents are copied into the real file, and the mark is cleared. Only one save is in progress at a time.

A journal that exists and is not committed may be deleted at any time; its contents are discarded. When there is no journal, the editor may copy the real file into a new journal as a backup. The file and the journal both start with no contents.

Two sentences from the editor's team, which you turn into `Safety`: **an uncommitted journal is never a stale copy of the file, and a committed save is never thrown away.**

And the chapter's sentence, which you turn into a mapping: **to the user, a save is atomic.** `GateRef.tla` states the atomic file: a request, then a commit that happens all at once. Read the file's contents off the editor's variables, so that every editor step is a file step or a stutter.

The skeleton gives you the variables, the action names and the witness `Saved`. You write `TypeOK`, `Init` and the five actions in `FileSave.tla`, and `Safety` and `Ref` in `FileSaveProps.tla`. Do not rename anything, and do not change `GateRef.tla` or the two `MCFileSave` files.

## Required interface

| Item | Value |
|---|---|
| Module | `FileSave` (in `FileSave.tla`) |
| CONSTANTS | `Contents` (the grader uses `{c1, c2}`), `None` (a model value) |
| VARIABLES | `save`, `journal`, `present`, `committed`, `disk` |
| Supplied | `vars`, `Next`, `Spec`, `Saved` |
| You write | `TypeOK`, `Init`, `Request(c)`, `WriteJournal`, `Apply`, `Discard`, `Backup` |
| Property (`FileSaveProps.tla`) | `Safety`, a state predicate |
| Mapping (`FileSaveProps.tla`) | `Ref == INSTANCE GateRef WITH file <- …`; `save` is substituted by name |
| Supplied check | `MCFileSave.tla` and `.cfg`: the refinement step as a check you can run, with the witness `RefHasContents` on the file |

## What the grader checks

1. Every name in the table exists.
2. Your own `FileSave.cfg` passes, with every action firing and `Saved` reached.
3. Hidden invariants about uncommitted journals, committed journals and requests hold on your spec, and so does a hidden action property: every backup leaves a journal present.
4. Every action fires.
5. Hidden witnesses are reached: a committed journal, contents in the file, a journal deleted after it was applied, an uncommitted journal holding contents, and, through your mapping, a file holding saved contents.
6. Your `Safety` holds on the reference spec and is violated by every hand mutant, and by every systematic mutant the reference property catches. A surviving hand mutant is named, with a lesson to revisit.
7. Your spec implements `Ref!Spec` in the grader's model (`Contents = {c1, c2}`): seen through your mapping, every behavior of your editor is a behavior of the atomic file.

When the refinement step fails, run `./tla check chapters/11-refinement/gate/twin/MCFileSave.cfg`. It checks the same refinement as two properties, `RefInit` and `RefStep`, and prints the failing half and the trace. Read it as in lesson 11-04.

Run it from the repository root:

```sh
./tla check --gate 11 --twin
```

Hints: `HINTS.md`, under "11-gate-twin hint 1" to "hint 3". A pass with hint 3 open counts as "passed with help". Take the twin at least a day after a failed attempt at the primary.
