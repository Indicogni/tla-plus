<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 16-review · Answer

**The flaw.** `CallModel` counts a call against the budget only when the reply parses: `calls' = IF r = "malformed" THEN calls ELSE calls + 1`. A model that returns malformed output forever never brings `calls` to `Budget`, so `OutOfBudget` never fires and the loop never stops. The pull request's reason, that the provider does not bill malformed completions, is a claim to check in the provider's pricing terms, not in a PR description, and the answer does not depend on it: it confuses the budget's two jobs. It caps cost, and it forces the loop to stop. Uncounted calls keep the first and break the second.

**How TLC shows it.** `WithinBudget` passes, and that was the trap: a call that is never counted can never exceed the budget. The invariant was true and checked the wrong thing. `MCRetryingAgent.fixed.cfg` adds `PROPERTY EventuallyDone`, which is what the budget exists to secure, and TLC prints a lasso: the model returns a malformed reply, the harness queues a repair, and the loop returns to the same call with `calls` unchanged, forever. Weak fairness on `Next` is satisfied the whole time, because every step in the lasso is a real step.

**The fix.** Count every call: `calls' = calls + 1`. Both cfgs then pass, every action fires, and both witnesses are reached. The review comment asks the teammate to add `PROPERTY EventuallyDone` to their own cfg; the solution leaves `RetryingAgent.cfg` as the learner has it, so the course checks the same file you run. Two other edits make the property pass, and both fail the review because they change the model of the world instead of the loop. Strong fairness on a well-formed reply assumes the model eventually stops returning garbage; that is why the reviewed cfg checks `MCFairSpec`, the course's own weak fairness, and not `FairSpec`. Removing `"malformed"` from `Replies` deletes the failure outright, and the witness `AnsweredAfterRepair` can no longer be reached. Repairing at most once per call is a reasonable alternative design that also terminates; it needs a counter of its own.

If cost really must exclude malformed replies, keep two counters: one for billing, one for attempts, and put the budget check on attempts.

**A review comment.**

> `CallModel` does not count malformed replies, so a model that keeps returning unparseable output loops forever without ever reaching the budget check; `WithinBudget` still passes because uncounted calls cannot exceed anything. I found it by adding `PROPERTY EventuallyDone` to the cfg, which the budget is there to make true, and reading TLC's lasso. Please count every call against the attempt budget (track billed calls separately if you need them for cost), and keep `EventuallyDone` in the cfg.
