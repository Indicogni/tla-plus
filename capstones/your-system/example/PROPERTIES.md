<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Properties of the webhook relay

The worked example's `PROPERTIES.md`, filled in from `templates/PROPERTIES.md`. Every formula is copied from `RelayProps.tla` or `MCRelay.tla`; every verdict is the `@expect` of a committed cfg, so `./tla check` confirms it.

## Summary

| Property | Kind | Checked by | Killed mutant |
|---|---|---|---|
| `AtMostOnce` | invariant | `RelayProps.cfg`, `RelayProps.sym.cfg` | `hand-mutants/M1-no-dedup` |
| `NoConfirmWithoutBooking` | invariant | `RelayProps.cfg`, `RelayProps.sym.cfg` | `hand-mutants/M2-confirm-on-send` |
| `ConfirmedStays` | action property | `RelayProps.cfg`, `RelayProps.sym.cfg` | `hand-mutants/M3-shop-forgets` |
| `EveryEventConfirmed` | liveness | `RelayProps.live.cfg` | `hand-mutants/M4-ignore-duplicates` |
| The relay implements `RelayPromise` | refinement | `MCRelay.cfg`, `MCRelay.live.cfg` | `hand-mutants/M1-no-dedup` (safety half), `hand-mutants/M4-ignore-duplicates` (liveness half) |

## `AtMostOnce`

**The owner's sentence.** "Stock for an order is booked at most once, however often the event is delivered."

**The formula.**

```tla
AtMostOnce == \A e \in Events : booked[e] <= 1
```

`booked` counts bookings. The warehouse never reads it; it exists so that this sentence can be written about what happened rather than about what the warehouse remembers. A property over `seen`, the dedup table, would check the mechanism against itself.

**Kind and cfg.** Invariant, in `RelayProps.cfg` with the witnesses `AllConfirmed` (every event delivered) and `AckLost` (an ack dropped after a booking, the state from which only a repeat delivery can finish the job). `RelayProps.sym.cfg` checks it again with the events treated as interchangeable.

**The mutant it kills.** `M1-no-dedup`: "Apply no longer checks the dedup table: the warehouse books every copy that arrives." Its `RelayProps.cfg` expects `violation AtMostOnce`.

**What it does not say.** That stock is booked at all. A warehouse that books nothing satisfies it forever. `EveryEventConfirmed` and `NoConfirmWithoutBooking` together cover that.

## `NoConfirmWithoutBooking`

**The owner's sentence.** "The shop shows an order as delivered only after the warehouse has booked it."

**The formula.**

```tla
NoConfirmWithoutBooking == \A e \in confirmed : booked[e] >= 1
```

**Kind and cfg.** Invariant, in the same cfgs as `AtMostOnce`.

**The mutant it kills.** `M2-confirm-on-send`: "The shop shows an order as delivered as soon as the send call returns, before any ack." Its `RelayProps.cfg` expects `violation NoConfirmWithoutBooking`.

**What it does not say.** Anything about the ack itself. A shop that confirmed after reading the warehouse's database directly would satisfy it. That is fine: the owner cares that the booking happened, not how the shop learned of it.

## `ConfirmedStays`

**The owner's sentence.** "An order shown as delivered never goes back to pending."

**The formula.**

```tla
ConfirmedStays == [][confirmed \subseteq confirmed']_vars
```

Read it "always, every step keeps `confirmed` or grows it". It is a property of steps, not of states, so it goes in the cfg as a `PROPERTY`, never as an `INVARIANT`.

**Kind and cfg.** Action property, in the same cfgs.

**The mutant it kills.** `M3-shop-forgets`: "The shop keeps its delivered table in memory, so a restart puts every order back to pending." Its `RelayProps.cfg` expects `property ConfirmedStays`. No action of `Relay` ever shrinks `confirmed`, so this property can only fail when someone adds or changes an action. That is exactly the change it guards against.

**What it does not say.** How soon an order is shown as delivered, or that it ever is.

## `EveryEventConfirmed`

**The owner's sentence.** "Every order event is eventually shown as delivered."

**The formula.**

```tla
EveryEventConfirmed == \A e \in Events : <>(e \in confirmed)
```

Read `<>` as "eventually".

**Kind and cfg.** Liveness, under `FairSpec` in `RelayProps.live.cfg`. Without fairness it fails (`RelayProps.unfair.cfg` expects `property EveryEventConfirmed`): a relay that stops breaks no safety property. With weak fairness only it fails too (`RelayWeakFair.cfg`), because the network may drop each copy before it is received, so a receive is possible only now and then. `DECISIONS.md` gives each fairness conjunct its mechanism.

**The mutant it kills.** `M4-ignore-duplicates`: "The warehouse drops a repeat of an event it has booked instead of acking it again." Its safety cfg expects `pass`: dropping repeats books nothing twice. Its `RelayProps.live.cfg` expects `property EveryEventConfirmed`: if the one ack is lost, the shop resends forever and the warehouse never answers. A bug that only a liveness property catches.

**What it does not say.** "Soon". It also holds only under the fairness in `Relay.tla`; if the network can drop every copy forever, nothing is delivered and no design can fix that.

## The refinement: the relay implements `RelayPromise`

**The owner's sentence.** "Each order event is booked once, then shown as delivered, and every event gets there." That sentence, with no network, no acks and no dedup table, is the whole of `RelayPromise.tla`.

**The formula.** In `MCRelay.tla`:

```tla
Promise == INSTANCE RelayPromise WITH times <- booked, delivered <- confirmed
```

`MCRelay.cfg` checks `PromiseInit` and `PromiseStep`, the safety half of `Promise!Spec`, with the witness `ShadowAllDelivered` on the promise's side. `MCRelay.live.cfg` checks `PromiseLiveness` under `FairSpec`.

**The mutants it kills.** `M1-no-dedup` again: its `MCRelay.cfg` expects `property PromiseStep`, because a second booking is a step the promise does not allow. The promise counts bookings instead of keeping a set of booked events on purpose: with a set, a second booking would leave the promise's state unchanged, a stutter, and the refinement could not see it. `M4-ignore-duplicates` again: its `MCRelay.live.cfg` expects `property PromiseLiveness`, because a booked event whose ack is lost is never shown as delivered.

Neither mutant dies on the refinement alone: `M1` also breaks `AtMostOnce`, and `M4` also breaks `EveryEventConfirmed`. No mutant here is caught by the refinement and nothing else. What it adds is the owner's promise in a second form, with no network, acks or dedup table in it, that a reader can hold against the owner's sentence directly.

**What it does not say.** Anything the promise leaves out: which message carried what, how many resends it took.

## Requirements we could not state

- "A booking happens within a minute of the order." The model has no clock, and a resend may happen at any moment. Real time is out of reach of these checks.
- "The right quantity of stock is booked." The model has no payloads.
- "Stock is booked only for an order the shop sent." The model forgets a message once the network drops it, so stating this needs a history variable recording every send, which nothing else needs. Model checking leaves it open, because no property above mentions what was sent: an `Apply` that ignored whether the event had arrived would break none of them as written. The TraceSpec does check it in the logs it sees: a log with an `apply` and no `send` before it is rejected at that entry (`RelayTrace.unsent.cfg`).
- "Events are booked in the order the shop created them." The owner did not ask for it, and the network reorders, so the relay could not promise it without a sequence number. Recorded so that nobody assumes it.
