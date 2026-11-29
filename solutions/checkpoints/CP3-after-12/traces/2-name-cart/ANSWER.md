<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
<!-- lint-allow: number reason=the task number in the title, not a count -->
# CP3 trace 2 · Answer

**1. The step.** From state 3 to state 4. <!-- lint-allow: number reason=state numbers of the trace in TASK.md, which matches generated/out for NameCart -->

**2. The action.** `Expire`. Its guard is `status # "free"`, which a paid name satisfies, so the cleanup job frees a name somebody has bought. Seen through the mapping, the shadow goes from `c1` back to `Nobody`. `NameRegistry`'s only action, `Register(c)`, needs the owner to be `Nobody` before the step, and here it is `c1`. And the shadow changed, so the step is not a stuttering step either. `[][Registry!Next]_Shadow` allows exactly those two kinds of step, so this one breaks it. The comment above `Expire` says "any name that is not free"; the operator says the same, and both are wrong. The job was meant to expire carts.

**3. Why the first step is fine.** `AddToCart` changes `status` and `holder`, but the shadow is `Nobody` before and after: a held name is not owned yet. Seen through the mapping, nothing moved, which is a stuttering step, and `[][Registry!Next]_Shadow` allows it. The intent never needs an action for steps it cannot see. The step from 2 to 3 is a `Register(c1)` step: the shadow goes from `Nobody` to `c1`. <!-- lint-allow: number reason=state numbers of the trace in TASK.md, which matches generated/out for NameCart -->

**4. The fix, and the bad fix.** Change `Expire`'s guard to `status = "held"`. `MCNameCart.fixed.cfg` checks the checkout with that guard against both halves of the intent, finds no violation, and reaches a state where somebody owns the name. The fixed checkout stops once the name is paid for, so that cfg turns deadlock checking off and says why.

The teammate's mapping makes the registrar's owner `Nobody` in every state. Then every step of the checkout is a stuttering step of the registrar, and the check passes whatever the checkout does. `MCNameCart.frozen.cfg` checks that mapping against the broken checkout, the one in this trace, and finds no violation. A refinement check that cannot fail tells you nothing. Ask the witness question: can the registrar's owner ever be anyone but `Nobody`? Under this mapping, no, so the pass is vacuous. (`Owned`, which `MCNameCart.frozen.cfg` does reach, is stated through the real mapping, `Shadow`: the checkout sells the name, and the frozen mapping never shows it.)

**Why the answer is not an accident of this trace.** TLC printed one shortest trace, with `c1` because of its own tie-break; `c2` gives an equally short one. The claims above do not depend on which customer it is. `MCNameCart.cfg` checks, over every behavior, that the only steps which move the shadow in a way `NameRegistry` forbids are `Expire` steps on a paid name.

If you named state 4 as the bad state: no state predicate can tell it apart from state 1, and state 1 is fine. The refinement breaks on a step, which is why `RegistryStep` is checked as a property and not as an invariant. <!-- lint-allow: number reason=state numbers of the trace in TASK.md, which matches generated/out for NameCart -->
