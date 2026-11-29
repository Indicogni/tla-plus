<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Reference: the payment webhook

One good answer, not the only one. Compare the shape, not the spelling: an answer that names things differently is right if every property has a mutant it kills and every passing cfg reaches its witnesses with full coverage.

Run everything here with:

```sh
./tla check solutions/capstones/essentials/practice
```

## Properties

| Property | Sentence | Formula | Kind | Killed by | What the trace shows |
|---|---|---|---|---|---|
| `CreditOnce` | 1 | `\A o \in Orders : credits[o] <= 1` | invariant | `MCNoDedup.cfg`: `violation CreditOnce` | An order is handled, its acknowledgement is lost or still in flight when the provider retries, and the retry is handled as a new payment. |
| `AckedMeansCredited` | 2 | `\A o \in acked : credits[o] >= 1` | invariant | `MCCustomerKeyedDedup.cfg`: `violation AckedMeansCredited` | One order is handled; the other order's event then looks like a repeat, is acknowledged and is not credited, and the provider receives that acknowledgement. |
| `EveryPaidCredited` | 3 | `\A o \in Orders : (o \in paid) ~> (credits[o] >= 1)` | liveness | `MCNoRetry.live.cfg`: `property EveryPaidCredited` | An order is paid, its only event is lost, and nothing ever sends it again. |

Sentence 2 is an invariant even though it sounds like a rule about steps: the provider's set `acked` and the ledger are both in the state, so "whenever the provider has heard 'got it', the order is credited" is a statement about every single state.

## The set as a team

- `MCCustomerKeyedDedup.creditonce.cfg`: mutant 2 passes `CreditOnce`, with full coverage and both orders acknowledged (`AllAcked`). A handler that credits too little never credits twice, so among the safety properties `CreditOnce` alone would let it ship. The liveness property catches it as well (`MCCustomerKeyedDedup.live.cfg`): the claim here is about the safety properties only.
- `MCNoRetry.cfg`: mutant 3 under the safety cfg reports a deadlock, not a violation. The mutant only removes steps, so every state it reaches is a state the reference reaches, and every invariant that holds on the reference holds on it. No safety property can see a step that never happens. The deadlock check catches this one because a lost event with no retry leaves the run stuck. `MCNoRetry.live.cfg` turns deadlock checking off, with the reason in its comment, to show that the liveness property catches it on its own.

## Witnesses

| Witness | Why only the real work reaches it |
|---|---|
| `DuplicateAbsorbed` | the provider holds an acknowledgement for `o` and another is in flight. Only a second `Handle(o)` sends the second, and only a retry brings `o` back after the first was handled: a duplicate arrived and was absorbed, with `credits[o] = 1` |
| `BothSettled` | both orders acknowledged, and each credited once, no more and no less. The credits matter: a handler that acknowledges without crediting (`IF seen # {}` in place of `IF o \in seen`) reaches `acked = Orders`, and with properties too weak to object, it would pass a witness that looked only at `acked` |

## Fairness

| Assumption | The real mechanism | Why this kind |
|---|---|---|
| `WF_vars(Retry(o))` | the provider's retry timer | while an order is paid, unacknowledged and has no event in flight, `Retry(o)` stays enabled: nothing but the retry itself or an acknowledgement changes that |
| `SF_vars(Handle(o))` | the network: a request that keeps being sent gets through at last | the network can lose the event each time, so `Handle(o)` is enabled, then not, then enabled again. Weak fairness allows "lost every time"; `MCWeakHandle.live.cfg` shows the lasso, which loops through a retry and a loss. That loop is a livelock: something can always happen, so no deadlock check sees it, and only a liveness property does |

Nothing is fair to the customer (`Pay`) or to loss. The strong fairness is an assumption about the network, not something the shop's code can provide; `DECISIONS.md` should say so.

## Decisions worth having made

- **One copy per event in flight.** `hooks` is a set, so a retry while a copy is in flight would change nothing; `Retry` requires that no copy is in flight. Duplicates come from a retry after a delivery, which is where they come from in practice.
- **The dedup table and the ledger are written in one step.** `Handle` is one transaction. A handler that commits the credit and records the id in two transactions is a fourth mutant worth writing, and it needs a crash between them to go wrong.
- **Two orders.** The smallest set in which a dedup table keyed by the wrong thing can mistake one order for another; mutant 2 needs both.
- **`Settled`.** A disjunct of `Next` that is enabled only when the run is over. Its step changes nothing, so it adds no behaviors; it gives the end state a successor, so deadlock checking can stay on and a deadlock report means an order really is stuck. The comment in the spec says so.
- **Not modelled:** amounts, refunds, signatures and replayed requests from an attacker, the provider giving up after some number of retries, crashes of the shop between the credit and the answer, more than two orders. The learner's extension (`practice/README.md`) should take one of these, or another of its own; this reference has none, so compare your extension with your own reasoning, not with this file.

## What `./tla mutate` left alive (stretch)

```sh
./tla mutate solutions/capstones/essentials/practice/PaidWebhook.tla --cfg solutions/capstones/essentials/practice/PaidWebhookProps.cfg
```

The mutator judges by the safety cfg's invariants only. Each survivor, by the description it prints:

| Survivor | Verdict and reason |
|---|---|
| a disjunct of `Next` dropped (`Pay`, `Retry`, `Handle`, `LoseHook`) | removes behaviors. Coverage objects; for `Retry`, the deadlock check and the liveness property object too (mutant 3) |
| `Pay`, "frame: … left out of UNCHANGED, `paid' = paid` added" | removes behaviors: `paid' = paid` contradicts adding `o`, so `Pay` never fires. Coverage objects |
| `Pay`, guard 1 replaced by `TRUE` | does not matter to these sentences: `paid` is a set, so a second payment of the same order is invisible, and its event is absorbed by the dedup table. Paying twice is about amounts, which are not modelled |
| `Retry`, guard 1 replaced by `TRUE` | **a gap.** The provider sends "paid" for an order nobody paid, and the shop credits it. No sentence of the owner's forbids that. A fourth sentence would: "we credit only paid orders", as the invariant `\A o \in Orders : credits[o] >= 1 => o \in paid`. In this mutant `Retry` puts an unpaid `o` in `hooks` and `Handle` credits it, so that invariant fails; on the reference, an order enters `hooks` only through `Pay`, which puts it in `paid` in the same step, or through `Retry`, which needs it paid already, and `paid` never shrinks. In the real system this is the forged or mistaken event, which is why the signature check matters even though it is out of scope here |
| `Retry`, guard 2 replaced by `TRUE` | does not matter to these sentences: the provider resends after it has heard "got it", and the dedup table absorbs every copy. It costs traffic, not money |
| `Retry`, guard 3 replaced by `TRUE` | does not matter: `hooks` is a set, so resending while a copy is in flight changes nothing |
