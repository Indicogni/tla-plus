<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP1 trace · The handbook page: answer

**1. The step.** <!-- lint-allow: number reason=state indices into the golden trace in TASK.md --> From state 3 to state 4. The steps from state 1 to state 2 and from state 2 to state 3 change only `status`, so for the subscript `rev` they are stuttering steps, and the rule allows them whatever `status` says. The step from 3 to 4 changes `rev`, so `[status = "draft"]_rev` requires `status = "draft"` in the state it starts from, state 3. There `status` is "approved".

**2. The action.** <!-- lint-allow: number reason=state indices into the golden trace in TASK.md --> `Edit`. `Reformat` also changes `rev`, but its first conjunct is `status = "draft"`, false in state 3, so `Reformat` cannot take that step. `Edit` can, because its guard is `status # "review"`. The comment above it says nobody may edit a page under review; the guard says exactly that and nothing about approved pages. That conjunct is the bug: the author meant "only drafts", and `status = "draft"` says it.

**3. The bad state.** <!-- lint-allow: number reason=state indices into the golden trace in TASK.md --> None. State 4, an approved page at revision 1, is a perfectly good state: an author who edits the draft first, then submits it and gets it approved, ends up in it too. What is wrong is how the trace got there. This is why the rule is an action property, written with `[]` and a subscript and checked on a `PROPERTY` line: it is a claim about steps, pairs of consecutive states. No state predicate over `status` and `rev` can tell this trace's state 4 from the honest one.

**Why the answer is not an accident of this trace.** TLC printed one shortest trace, and here it is the only one: a page needs `Submit` and `Approve` before it is approved, so the bad edit cannot come sooner than the third step. `MCHandbookPage.cfg` in this folder checks, over every behavior, that only `Edit` changes the text of a page that is not a draft. `MCHandbookPage.fixed.cfg` replaces `Edit` with a drafts-only version, finds no violation of `TextChangesOnlyInDraft`, and still reaches an approved page at revision 1.

<!-- lint-allow: number reason=state indices into the golden trace in TASK.md --> If you said "state 4 is bad": you read the property as an invariant. Ask what a predicate on one state would have to say to reject state 4 and accept the honest route to the same state. Nothing can.

Marking: question 1 is right if you named the step from state 3 to state 4; question 2 if you named `Edit` and its guard `status # "review"`, and ruled out `Reformat` by its guard. Both count toward the "both traces" line of the checkpoint README.
