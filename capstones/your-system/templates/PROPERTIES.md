<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Properties of <your system>

Copy this file to `my-system/PROPERTIES.md` and fill it in. One section per property, then the summary table. A property earns its place here only when you have seen it fail: on a mutant, on a cfg without fairness, or on a refinement that should not hold.

The worked example, `capstones/your-system/example/PROPERTIES.md`, is filled in.

## Summary

| Property | Kind | Checked by | Killed mutant |
|---|---|---|---|
| `<Name>` | invariant / action property / liveness / refinement | `<Module>Props.cfg` | `hand-mutants/M1-<slug>` |

## `<Name>`

**The owner's sentence.** What a person who owns the system would say, with no TLA+ in it and no mechanism in it. "No order is booked twice" is an owner's sentence. "Apply checks the dedup table" is a mechanism.

**The formula.** The operator, copied from `<Module>Props.tla`. It should mention variables only, never action names, so that it still means the same thing after someone rewrites the actions.

```tla
<Name> == ...
```

**Kind and cfg.** Invariant, action property (`[][...]_vars`), liveness (`<>`, `~>`, and the fairness it needs), or a refinement of an abstract spec. Name the cfg that checks it, and the witness in that cfg that shows the check is not vacuous.

**The mutant it kills.** The folder, the one-line `WHAT.md`, and the verdict `./tla check` gives on that folder. If no mutant you can think of is killed by this property and no other, say so: either the property is redundant or your mutants are too gentle.

**What it does not say.** The nearest requirement this formula leaves out. "At most once" says nothing about "at least once"; "eventually" says nothing about "soon".

## Requirements you could not state

Write down every requirement the owner cares about that you did not turn into a formula, and why: it needs real time, it is about data the model abstracts away, it is about the users' judgement. These go in `DECISIONS.md` under "What is not verified" as well.
