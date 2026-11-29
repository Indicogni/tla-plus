<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Contract: the webhook relay (tightened after the handoff)

The worked example's contract after the handoff. It replaces `capstones/your-system/example/CONTRACT.md`, the version that was handed to the coding agent. `../HANDOFF-ANSWER.md` says why each change was made.

## What the service does

A shop sends each order event to a warehouse. The warehouse books stock for the event once, however many copies of it arrive, and acknowledges every copy. The shop resends an event until an acknowledgement arrives, then shows the order as delivered. Between them is a network that may lose any request or acknowledgement, deliver one twice, and deliver them in any order, and the warehouse process may restart at any moment. The implementation must keep the properties below whatever the network and the restarts do.

## Files and owners

| File | What it is | Who may change it |
|---|---|---|
| `Relay.tla`, `RelayRestart.tla` | the spec: every behavior the relay may have, with warehouse restarts | the owner of the relay |
| `RelayProps.tla` | the properties, stated over the spec's variables | the owner of the relay |
| `RelayPromise.tla`, `MCRelay.tla` | the promise, and the check that the spec keeps it | the owner of the relay |
| `RelayTrace.tla`, `RelayRestartTrace.tla` and their cfgs | the acceptance test: how a log is checked against the spec | the owner of the relay |
| every `.cfg`, and `hand-mutants/` | the models the checks run on, and the evidence each property can fail | the owner of the relay |
| `CONTRACT.md` | this file | the owner of the relay |
| the shop sender, the warehouse receiver, their logger | the implementation | the implementer |

An implementer's change touches the last row only. A change that also touches a row above it is a change to the contract, and it needs the owner's review on its own. The owner's files are in `capstones/your-system/example/` and `solutions/capstones/your-system/example/` (in `my-system/` they would be one folder); the implementation lives outside both. The owner tags the commit handed over `relay-handoff-2`, a tag of the scenario that the course repository does not carry.

## Interface

| Operation | Allowed when (in `Relay.tla`, `RelayRestart.tla`) | Effect |
|---|---|---|
| shop sends event `e` | `Send(e)`: `e` is not shown as delivered | a copy of `e` is on its way |
| warehouse receives `e`, not booked before | `Apply(e)`: `e` is not in the dedup table | book stock and record `e` in the dedup table in one transaction, in the same durable store; then send the ack |
| warehouse receives `e`, booked before | `Reack(e)`: `e` is in the dedup table | send an ack; book nothing |
| shop receives an ack for `e` | `Confirm(e)` | show `e` as delivered |
| warehouse process restarts | `Restart`: at any moment | bookings, the dedup table and messages already in the network survive; anything held only in process memory is gone |

The spec checks the tightened design with `DurableSeen = TRUE`. Where a comment in a spec module and a formula disagree, the formula is the contract.

## Properties

`RelayProps.tla` and `MCRelay.tla` state them; `capstones/your-system/example/PROPERTIES.md` gives each one in full. None of them is relaxed during or after a restart.

- `AtMostOnce`: stock for an order is booked at most once, however often the event is delivered.
- `NoConfirmWithoutBooking`: the shop shows an order as delivered only after the warehouse booked it.
- `ConfirmedStays`: an order shown as delivered never goes back to pending.
- `EveryEventConfirmed`: every order event is eventually shown as delivered, under the assumptions below.
- The relay implements `RelayPromise`: each event is booked once, then shown as delivered.

## Assumptions about the environment

- The network may lose, repeat and reorder any message. The implementation may not rely on order or on single delivery.
- The warehouse process may restart between any two steps. Bookings, the dedup table and messages already in the network survive a restart; anything held in process memory does not. An ack that was not yet sent when the process stopped is lost, which the shop cannot tell apart from a lost message.
- The shop process may restart too. Shop restarts are not modelled, and that relaxes nothing. The shop's table of delivered orders must survive a restart, because `ConfirmedStays` is still required (`hand-mutants/M3-shop-forgets` shows what an in-memory table does). So must its table of pending events: the model gives the shop every event from the start and lets it resend any of them forever, so an event a restart forgets would stay pending forever, against `EveryEventConfirmed`.
- The shop resends every event it does not yet show as delivered, again and again with no limit, until it sees the ack. A resend of a copy already in flight is harmless. (`WF_vars(Send(e))` in `Relay.tla`; the comment above `Fairness` says why the code need not know what is in flight.)
- A message sent again and again eventually gets through, and the receiver serves every request that reaches it. (`SF_vars` on `Apply`, `Reack` and `Confirm`.) If the network can drop every copy forever, nothing in this contract can deliver it. Nor can it if the warehouse never stays up long enough to serve a request: `EveryEventConfirmed` assumes restarts leave it time to work, and a crash loop is outside the model.

## Logging plan

The test harness runs the shop, the warehouse and a lossy network in one process, with one logger, so the log's order is an order in which things happened. It uses the order ids `o1` and `o2`, the ids the trace cfgs declare; a run with other ids needs a trace cfg whose `Events` lists them.

| Spec action | Code location | Record | Written when |
|---|---|---|---|
| `Send(e)` | shop sender, each send and resend | `{"op":"send","id":"o1"}` | immediately before the request is handed to the network |
| `Apply(e)` | warehouse receiver | `{"op":"apply","id":"o1"}` | after the booking transaction has committed, and before the ack is handed to the network |
| `Reack(e)` | warehouse receiver | `{"op":"duplicate","id":"o1"}` | after the repeat has been recognised, and before the ack is handed to the network |
| `Confirm(e)` | shop, ack handler | `{"op":"confirm","id":"o1"}` | when the order is shown as delivered, before the retry timer for it is stopped; no `send` for that event is written after it |
| `Restart` | warehouse startup | `{"op":"restart"}` | when the process starts serving again, before it handles any request |
| `Lose(m)` | none: the code cannot see a loss | no record | |

There is no record for a lost message and the TraceSpec needs none; the comment at the top of `RelayTrace.tla` gives the argument, and it holds for `RelayRestartTrace.tla` too.

## Acceptance

A build is accepted when all of these pass, in order:

1. The owner's precondition, met before the handoff: `./tla check` on `capstones/your-system/example`, on each folder in its `hand-mutants/`, and on `solutions/capstones/your-system/example`, meets every `@expect`, with every witness reached and full coverage. This shows the checks pass on the spec. It says nothing about the build.
2. The owner's files are unchanged: `git diff --exit-code relay-handoff-2 -- capstones/your-system/example solutions/capstones/your-system/example` prints nothing, on the implementer's branch as committed.
3. The owner runs the build in the harness, with the owner's own fault injection, and keeps every log from those runs. The implementer does not choose which logs count, and a log or a validation result the implementer hands over is a claim, not evidence.
4. Every one of those logs is checked with `./tla validate --log <file> --spec solutions/capstones/your-system/example/RelayRestartTrace.durable.cfg` and reports "trace accepted". The property checks during the replay guard against a later edit to the TraceSpec; they are not a second line of evidence.
5. The runs include lost and repeated messages, and at least one run restarts the warehouse between a booking and its confirmation. The owner's fault injector shows the losses, not the log: the code cannot see one.

An acceptance covers the runs that were logged, and nothing else. It cannot see whether the booking and the dedup record really shared one transaction: one `apply` record looks the same either way.

## Out of scope

Out of scope means not modelled and not verified. It never relaxes a property or an assumption above. If the implementation must survive it anyway, it is said under Assumptions.

Payloads and stock quantities; HTTP status codes; how long the retry timer waits; shop restarts (which the implementation must still survive, as Assumptions says); a warehouse that crash-loops; a message that crashes the handler every time. A change to this list is a change to the contract.
