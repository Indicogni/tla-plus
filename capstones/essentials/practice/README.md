<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Practice system: a payment webhook

This file is course text, not a fixture.

Use this system if nothing from your work can be modelled or leave your employer's walls, or as a rehearsal. The deliverables and the rubric are the same as for your own system, plus one extension of your choice.

## The system

A payment provider tells a shop that an order is paid by sending a "paid" event to the shop's server: a webhook. Until the shop answers "got it", the provider resends on a timer. The network can lose the event or the answer, so the shop can receive the same event twice. The handler, in one database transaction: if the event's id is not in the dedup table, credit the order; record the id; answer "got it". The owner signs three sentences:

1. We never credit an order twice.
2. When the provider hears "got it", the money is in the ledger.
3. Every paid order is credited in the end.

Out of scope: checking the provider's signature, and replays from an attacker. Dedup handles retries, not forgeries.

`PaidWebhook.tla` supplies the variables, `Next` and `Spec`; everything else is a gap with a one-line description, and the comment above `Settled` says why that step exists. `PaidWebhookProps.tla` has a gap per sentence and two witnesses. You write both cfgs.

## Your extension

The supplied variables and actions are an abstraction chosen for you. Once the base passes, copy it to `my-system/essentials/`, extend it once, and justify that in `DECISIONS.md`. For example: a handler that credits and records the id in two transactions with a crash between them, or a provider that gives up after a fixed number of retries. Without an extension, abstraction scores 1 at most.

## Steps

1. Run `./tla check capstones/essentials/practice`. Both cfgs stop with the TLC error `current state is not a legal state`. Open the file on the `raw log:` line: in the initial state TLC was building, one variable is `null`.
2. Fill gaps g1 to g9 and the safety cfg. Run until it passes with full coverage and both witnesses reached.
3. Write the three properties. Which are invariants, and which is not?
4. Write a mutant per property, as the worked example does. Worth trying: a handler that forgets the dedup table, a table keyed by the wrong thing, a provider that never resends. For one of these no safety property can notice. Which, and why?
5. Fill gap g10 and write the liveness cfg. Which steps need fairness, and which kind? Commit a cfg with a weaker assumption that fails, and say how its counterexample ends: a loop back to an earlier state, or stuttering forever.
6. Make your extension, then fill in the five templates.

Stuck? `HINTS.md` has three hints. The reference is in `solutions/capstones/essentials/practice/`; open it after you have a passing answer.

Done when: `./tla check capstones/essentials/practice` prints "goal met: pass" for both cfgs; every mutant cfg you wrote meets its `@expect`; your weaker-fairness cfg fails; no fairness sits on `Pay` or on a loss action; and your `SCORECARD.md` scores 2 or more on every skill.
