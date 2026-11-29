<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Practice system: a payment webhook

Use this system if nothing from your work can be modelled or leave your employer's walls, or as a rehearsal. The deliverables and the rubric are the same as for your own system, plus one extension of your choice.

## The system

A payment provider tells a shop that an order is paid by sending a "paid" event to the shop's server: a webhook. Until the shop answers "got it", the provider resends on a timer. The network can lose the event or the answer, so the shop can receive the same event twice. The handler, in one database transaction: if the event's id is not in the dedup table, credit the order; record the id; answer "got it". The owner signs three sentences:

1. We never credit an order twice.
2. When the provider hears "got it", the money is in the ledger.
3. Every paid order is credited in the end.

Out of scope: checking the provider's signature, and replays from an attacker. Dedup handles retries, not forgeries.

`PaidWebhook.tla` supplies the variables, `Next` and `Spec`; everything else is a gap with a one-line description, and the comment above `Settled` says why that step exists. `PaidWebhookProps.tla` has a gap per sentence and two witnesses. You write both cfgs.

## Your extension

The supplied variables and actions are an abstraction chosen for you. Once the base passes, copy it to `my-system/essentials/`, extend it once, and justify that in `DECISIONS.md`. For example: a handler that credits and records the id in two transactions, or a provider that gives up after a fixed number of retries. Without an extension, abstraction scores 1 at most.

## Steps

1. Run `./tla check capstones/essentials/practice`. Both cfgs stop with the TLC error `current state is not a legal state`. Open the file on the `raw log:` line: in the initial state TLC was building, one variable is `null`. The Java error from `_JsonTrace` below it comes from the same `null`.
2. Fill g1 to g9 in `PaidWebhook.tla`, the three properties (g1 to g3 in `PaidWebhookProps.tla`) and g1 in `PaidWebhookProps.cfg`. Which properties are invariants, and which is not? Run until the safety cfg passes with full coverage and both witnesses reached. A TLC warning that an invariant is "a constant-level formula" means it mentions no variable: it is still a placeholder.
3. Write a mutant per property, as the worked example does. Worth trying: a handler that forgets the dedup table, a table keyed by the wrong thing, a provider that never resends. For one of these, none of the owner's invariants can notice. Which? What does your safety cfg report on it instead, and why?
4. Fill g10 in `PaidWebhook.tla` and g1 in `PaidWebhookProps.live.cfg`. Which steps need fairness, and which kind? Commit a cfg with a weaker assumption that fails, and say how its counterexample ends: a loop back to an earlier state, or stuttering forever. Then run every mutant under the liveness cfg too: a mutant that breaks a sentence but passes that sentence's formula means the formula says something else.
5. Make your extension, then fill in the five templates.

Stuck? `HINTS.md` has three hints. The reference is in `solutions/capstones/essentials/practice/`; open it after you have a passing answer.

Done when: `./tla check capstones/essentials/practice` prints "goal met: pass" for both cfgs; every mutant cfg you wrote meets its `@expect`; your weaker-fairness cfg fails; no fairness sits on `Pay` or on a loss action; and your `SCORECARD.md` scores 2 or more on every skill.
