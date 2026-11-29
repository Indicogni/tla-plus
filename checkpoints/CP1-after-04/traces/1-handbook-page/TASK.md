<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP1 trace · The handbook page

**Time:** about 10 minutes. Answer on paper first; run TLC only to check.

`HandbookPage.tla` models one page of a staff handbook. An author edits a draft, a reviewer approves the page or sends it back, a house-style bot reformats drafts, and an approved page can be withdrawn to a draft. The variable `rev` is the revision number of the text, so it changes exactly when the text does.

The editor's rule is written in the module as

```tla
TextChangesOnlyInDraft == [][status = "draft"]_rev
```

and `HandbookPage.cfg` checks it with a `PROPERTY` line. TLC reports it violated, with this trace. The action names are left out on purpose.

| State | `status` | `rev` |
|---|---|---|
| 1 | `"draft"` | `0` |
| 2 | `"review"` | `0` |
| 3 | `"approved"` | `0` |
| 4 | `"approved"` | `1` |

Read `HandbookPage.tla`, then answer:

1. At which step does the rule break? Name the two states it joins, by their numbers in the table.
2. Which action fired on that step? Two actions change `rev`. Say why it was not the other one, and which conjunct of the one that fired let the step happen.
3. Which state of the trace is bad on its own, the way a state that breaks an invariant is bad?

Then check your answers against the trace `./tla` prints, which names each action:

```sh
./tla check checkpoints/CP1-after-04/traces/1-handbook-page
```

The answer is in `solutions/checkpoints/CP1-after-04/traces/1-handbook-page/ANSWER.md`.
