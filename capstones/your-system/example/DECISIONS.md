<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Decisions about the webhook relay's model

The worked example's `DECISIONS.md`, filled in from `templates/DECISIONS.md`. As the brief asks, it was written last, after the handoff, from the files as they now are. Rows citing `solutions/…` mean `solutions/capstones/your-system/example/`.

## Abstractions

| What I left out or simplified | Why | What bug it could hide |
|---|---|---|
| Payloads and stock quantities: an event is an id | The properties are about how often, not how much | Booking the wrong quantity, or the right quantity for the wrong order |
| HTTP: a request is a message in a set; status codes, timeouts and connections are gone | A timeout and a loss look the same to the shop: no ack | A client that treats a 5xx as success and stops resending |
| Timers: the shop may resend at any moment | Every resend schedule is one of these behaviors | None for safety; liveness depends on the timer firing at all (see Fairness) |
| `Apply` is one step: book, record in the dedup table, ack | In the design the booking and the dedup record share one transaction in one durable store, and the ack follows the commit | Booking and dedup record committed in two transactions, even in the same store, with a crash between them: a double booking or a lost one |
| The ack is sent inside `Apply` | The warehouse sends it after the commit | An ack sent before the commit, then a crash: the shop shows an order that was never booked |
| `Events` is a constant: every event exists from the start, and the shop may resend any unconfirmed one forever | The properties are per event; when an order is created does not matter to them | A shop that keeps its pending events (its outbox) in memory: a restart forgets them, and they stay pending forever (`EveryEventConfirmed`) |
| `booked` counts bookings; the code never reads it | So that `AtMostOnce` is about what happened, not what the warehouse remembers | None: no action reads it |

## The environment

| Fault | In the model? | If not, why not, and what bug it could hide |
|---|---|---|
| Lost request or ack | Yes: `Lose` | |
| Repeated delivery | Yes: a received message stays in the set | |
| Reordering | Yes: the network is a set, not a queue | |
| Warehouse restart | Yes, since the handoff: `Restart` in `solutions/…/RelayRestart.tla`, with the dedup table durable (`RelayRestart.cfg` and `RelayRestart.live.cfg`, pass) or in memory (`RelayRestart.volatile.cfg`, fails `AtMostOnce`) | A restart is instant in the model. A warehouse that crash-loops, never up long enough to serve, is not modelled; it breaks the serving assumption under Fairness. |
| Shop restart | No | Could hide a delivered table or a pending table kept in memory. `hand-mutants/M3-shop-forgets` shows what the first does to `ConfirmedStays`; the second leaves events pending forever (see `Events` under Abstractions). The tightened contract requires both tables to be durable. |
| A message that crashes the handler every time | No | Breaks the fairness assumption: the warehouse never serves it. A poison event stays pending forever. |

## Bounds

| Constant | Value in the cfgs | Value in production | Why the small value is big enough |
|---|---|---|---|
| `Events` | three model values (the trace cfgs use the two ids in their logs) | an unbounded stream | Every action except `Finished` touches one event's part of the state: its messages, its dedup entry, its count, its delivered flag. `Finished` reads all events but changes nothing; it exists only so that TLC does not report deadlock. Fairness is also per event, so the argument covers liveness as well as safety: each event's behaviors are the same with one event or with a thousand, and the per-event properties would already hold with one. Three events test that argument rather than assume it, and let a booking interleave with two other events in flight; the argument, not the check, covers larger numbers. A bug that mixes up two events, such as a dedup table keyed by the wrong field, needs at least two. |

The network is a set of at most twice as many messages as events (an event and an ack each), so it needs no bound of its own, and no cfg uses a `CONSTRAINT`.

## Fairness

| Conjunct | The sentence it stands for | The mechanism that makes it true | What would break it |
|---|---|---|---|
| `WF_vars(Send(e))` | The shop keeps resending an undelivered event | The retry timer, which never gives up. In the model a send of a copy already in flight is a stutter, so the formula only bites when no copy is in flight; the code need not know. | A timer that gives up after a fixed number of tries |
| `SF_vars(Apply(e))` | An event sent again and again is eventually booked | A fair-lossy network, and a receiver that serves every request it gets | A partition that never heals; a poison event |
| `SF_vars(Reack(e))` | A repeat sent again and again is eventually acked | The same | The same; also a receiver that drops repeats (`M4`) |
| `SF_vars(Confirm(e))` | An ack sent again and again is eventually seen | The same, on the way back | The same |

Weak fairness is not enough for the three receives. The network may drop each copy before it arrives, so a receive is enabled only now and then, and weak fairness only forces an action that stays enabled. `RelayWeakFair.cfg` checks the same liveness property with weak fairness everywhere and expects it to fail. Fairness sits only on the relay's own actions, never on `Lose`: the network owes us nothing.

## Symmetry

The events are model values. No action, property or witness names one of them, orders them, or picks one with `CHOOSE`; `Next` quantifies over all of them alike. So any permutation of `Events` maps behaviors to behaviors and keeps every property's verdict, and `RelayProps.sym.cfg` adds `SYMMETRY Perms` to the safety check. If that argument were wrong, if some action, property or witness were not in fact symmetric, symmetry could hide a violation, and TLC does not check the argument. So the cfg without symmetry stays as the check. Symmetry is not used in any liveness or refinement cfg: a path in the graph reduced by symmetry mixes permuted states, so per-event fairness and per-event eventualities are judged against the wrong event, and TLC warns that it may miss a liveness violation (lesson 12-03).

## The refinement

`RelayPromise` has two variables. `times`, the number of bookings per event, maps to `booked`. `delivered` maps to `confirmed`. No history variable was needed: every step of the relay either changes one of them the way the promise allows or leaves both alone, which the promise sees as a stutter.

## Claims

- `RelayProps.cfg`: TLC found no violation of `TypeOK`, `AtMostOnce`, `NoConfirmWithoutBooking` or `ConfirmedStays` in the model with `Events = {e1, e2, e3}`, with no symmetry and no constraint, in which every action fired and the witnesses `AllConfirmed` and `AckLost` were reached. No fairness is involved in a safety check.
- `RelayProps.sym.cfg`: the same, with symmetry over `Events`, under the argument above.
- `RelayProps.live.cfg`: TLC found no violation of `EveryEventConfirmed` under `FairSpec` (weak fairness on sends, strong fairness on receives) in the model with `Events = {e1, e2, e3}`, without symmetry, every action firing and both witnesses reached.
- `MCRelay.cfg` and `MCRelay.live.cfg`: TLC found no violation of the promise's initial condition, its step relation or its fairness, under the mapping above, in the model with `Events = {e1, e2, e3}`, with the promise's witness `ShadowAllDelivered` reached.
<!-- lint-allow: number reason=run 1 is the name of the agent's first log, relay_agent-seed1.ndjson -->
- `RelayTrace.cfg`: run 1's records are the visible steps of some behavior of `Relay`, with losses and stuttering left out. The property checks during the replay add nothing to that (every matcher is an action of `Relay`, and `RelayProps.cfg` found no behavior of `Relay` that breaks them); they guard against a later edit to the TraceSpec.
- `RelayTrace.unsent.cfg`: a log with an `apply` and no `send` before it is rejected at that entry, although no property states "book only what was sent".
- `solutions/…/RelayRestart.cfg`: TLC found no violation of the safety properties in the model with warehouse restarts, a durable dedup table and `Events = {e1, e2, e3}`, with `RecoveredAfterRestart` reached. `RestartChangesOnlyHistory` passes too: with a durable table, a restart changes no variable of `Relay`, so this is the safety check again with restarts allowed, by construction.
- `solutions/…/RelayRestart.live.cfg`: TLC found no violation of `EveryEventConfirmed` under `RestartFairSpec` (Relay's fairness, none on `Restart`), with a durable table and `Events = {e1, e2, e3}`, without symmetry, every action firing and `RecoveredAfterRestart` reached. By construction too: a durable restart is a stutter of `Relay`.

## What is not verified

- Anything about shop restarts, poison events, or a warehouse that crash-loops: all are outside the model.
- That `Apply` is atomic in the code. The spec assumes one transaction; trace validation sees one `apply` record and cannot tell whether the booking and the dedup record were committed together.
- That the logger records what the code did, when it did it. A logger that writes `apply` before the commit, or a log written by hand, replays just as well.
- The code, beyond the runs that were logged. Run 1's acceptance covers run 1.
- Real time: how soon anything happens.
- Production numbers of events, beyond the independence argument under Bounds.
- "Stock is booked only for an order the shop sent." No property states it (`PROPERTIES.md` says why); only the TraceSpec checks it, and only in the logs it sees.
- Systematic mutation as evidence. `./tla mutate capstones/your-system/example/Relay.tla --cfg capstones/your-system/example/RelayProps.cfg` runs against the safety cfg, and a survivor there is a question to answer, not a result: either a real gap or a change that does not matter. The hand mutants are the committed evidence that each property can fail.

## Counterexamples I read

| Check | What failed | Design, mapping or intent? | What I changed |
|---|---|---|---|
| `RelayProps.unfair.cfg` | No fairness: the relay may stop anywhere | Neither: liveness needs fairness, as expected | Committed as a cfg that must fail |
| `RelayWeakFair.cfg` | Weak fairness: the network drops each copy, so a receive, by the warehouse or by the shop, is enabled only now and then, and weak fairness never forces it | Design: the assumption was too weak for a lossy network | Strong fairness on the receives, with the mechanism above |
| `hand-mutants/M4-ignore-duplicates` | Safety passes; liveness fails once an ack is lost | Intent: acking repeats is needed for "eventually", not for "at most once" | Kept `Reack` and wrote down why it matters |
| `RelayTrace.run2.cfg` | Run 2 rejected at entry 7, a second `apply` of `o1` | Design, in the build: an in-process dedup table, emptied by a restart the model left out | The contract, after the handoff (`MEMO.md`) |
| `solutions/…/RelayRestart.volatile.cfg` | With the dedup table in memory, a restart lets the warehouse book an event twice | Design: the agent's choice, written into the spec | Kept as a cfg that must fail; the tightened contract requires a durable table |
