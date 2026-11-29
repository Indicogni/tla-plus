<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 11-gate · The write-back cache

**Tier:** gate. **Time:** about 60 minutes. Graded by `./tla check --gate 11`. No AI for this one: write the spec, the property and the mapping yourself.

## The requirement

A processor stores values into one memory word through a one-line write-back cache. A store takes two steps. First the requested value lands in the cache line, which becomes valid and dirty, and the request is done. Later the dirty line is written back to memory and becomes clean. One request is outstanding at a time.

A clean, valid line may be evicted at any time: its contents are thrown away and it becomes invalid. An invalid line may be filled from memory and becomes valid. Memory and the line both start with no value.

Two sentences from the hardware team, which you turn into `Safety`: **the processor never sees a stale copy in a clean line, and a store memory has not seen is never thrown away.**

And the chapter's sentence, which you turn into a mapping: **to the processor, the cache is an atomic register.** `GateRef.tla` states it: a request, then a store that happens all at once. Read the register's value off the cache's variables, so that every cache step is a register step or a stutter.

The skeleton gives you the variables, the action names and the witness `WrittenBack`. You write `TypeOK`, `Init` and the five actions in `CachedRegister.tla`, and `Safety` and `Ref` in `CachedRegisterProps.tla`. Do not rename anything, and do not change `GateRef.tla` or the two `MCCachedRegister` files.

## Required interface

| Item | Value |
|---|---|
| Module | `CachedRegister` (in `CachedRegister.tla`) |
| CONSTANTS | `Vals` (the grader uses `{v1, v2}`), `None` (a model value) |
| VARIABLES | `req`, `line`, `valid`, `dirty`, `mem` |
| Supplied | `vars`, `Next`, `Spec`, `WrittenBack` |
| You write | `TypeOK`, `Init`, `Ask(v)`, `WriteLine`, `WriteBack`, `Evict`, `Fill` |
| Property (`CachedRegisterProps.tla`) | `Safety`, a state predicate |
| Mapping (`CachedRegisterProps.tla`) | `Ref == INSTANCE GateRef WITH reg <- …`; `req` is substituted by name |
| Supplied check | `MCCachedRegister.tla` and `.cfg`: the refinement step as a check you can run, with the witness `RefStored` on the register |

## What the grader checks

1. Every name in the table exists.
2. Your own `CachedRegister.cfg` passes, with every action firing and `WrittenBack` reached.
3. Hidden invariants about clean lines, dirty lines and requests hold on your spec, and so does a hidden action property: every fill leaves the line valid.
4. Every action fires.
5. Hidden witnesses are reached: a dirty line, a value in memory, a line evicted after a write-back, a clean valid line holding a value, and, through your mapping, a register holding a stored value.
6. Your `Safety` holds on the reference spec and is violated by every hand mutant, and by every systematic mutant the reference property catches. A surviving hand mutant is named, with a lesson to revisit.
7. Your spec implements `Ref!Spec` in the grader's model (`Vals = {v1, v2}`): seen through your mapping, every behavior of your cache is a behavior of the atomic register.

When the refinement step fails, run `./tla check chapters/11-refinement/gate/MCCachedRegister.cfg`. It checks the same refinement as two properties, `RefInit` and `RefStep`, and prints the failing half and the trace. Read it as in lesson 11-04.

Run it from the repository root:

```sh
./tla check --gate 11
```

Hints: `HINTS.md`, under "11-gate hint 1" to "hint 3". A pass with hint 3 open counts as "passed with help". The twin, in `twin/`, is the same task in another domain: take it at least a day after a failed attempt here.
