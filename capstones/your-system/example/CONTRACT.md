<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Contract: the webhook relay

The worked example's `CONTRACT.md`, filled in from `templates/CONTRACT.md`. This is the contract exactly as it was handed to the coding agent, and the handoff practice in `../BRIEF.md` starts from it. It is a careful contract, and it still has gaps; finding them is the practice. The version tightened after the handoff is `solutions/capstones/your-system/example/CONTRACT.md`.

## What the service does

A shop sends each order event to a warehouse. The warehouse books stock for the event once, however many copies of it arrive, and acknowledges every copy. The shop resends an event until an acknowledgement arrives, then shows the order as delivered. Between them is a network that may lose any request or acknowledgement, deliver one twice, and deliver them in any order. The implementation must keep the properties below whatever the network does.

## Files and owners

| File | What it is | Who may change it |
|---|---|---|
| `Relay.tla` | the spec: every behavior the relay may have | the owner of the relay |
| `RelayProps.tla` | the properties, stated over the spec's variables | the owner of the relay |
| `RelayPromise.tla`, `MCRelay.tla` | the promise, and the check that the spec keeps it | the owner of the relay |
| `RelayTrace.tla` and its cfgs | the acceptance test: how a log is checked against the spec | the owner of the relay |
| every `.cfg`, and `hand-mutants/` | the models the checks run on, and the evidence each property can fail | the owner of the relay |
| `CONTRACT.md` | this file | the owner of the relay |
| the shop sender, the warehouse receiver, their logger | the implementation | the implementer |

An implementer's change touches the last row only. A change that also touches a row above it is a change to the contract, and it needs the owner's review on its own. Every owner's file is in `capstones/your-system/example/`, and the implementation lives outside it. The owner tags the commit handed over `relay-handoff`. That tag belongs to the scenario: the course repository has none, because this handoff is canned. In your own repository, make the tag when you hand over.

## Interface

| Operation | Allowed when (in `Relay.tla`) | Effect |
|---|---|---|
| shop sends event `e` | `Send(e)`: `e` is not shown as delivered | a copy of `e` is on its way |
| warehouse receives `e`, not booked before | `Apply(e)`: `e` is not in the dedup table | book stock and record `e` in the dedup table in one database transaction; then send an ack |
| warehouse receives `e`, booked before | `Reack(e)`: `e` is in the dedup table | send an ack; book nothing |
| shop receives an ack for `e` | `Confirm(e)` | show `e` as delivered |

Where a comment in `Relay.tla` and a formula disagree, the formula is the contract.

## Properties

`RelayProps.tla` and `MCRelay.tla` state them; `PROPERTIES.md` gives each one in full.

- `AtMostOnce`: stock for an order is booked at most once, however often the event is delivered.
- `NoConfirmWithoutBooking`: the shop shows an order as delivered only after the warehouse booked it.
- `ConfirmedStays`: an order shown as delivered never goes back to pending.
- `EveryEventConfirmed`: every order event is eventually shown as delivered, under the assumptions below.
- The relay implements `RelayPromise`: each event is booked once, then shown as delivered.

## Assumptions about the environment

- The network may lose, repeat and reorder any message. The implementation may not rely on order or on single delivery.
- The shop resends every event it does not yet show as delivered, again and again with no limit, until it sees the ack. In the code this is the retry timer, and it never gives up. A resend of a copy already in flight is harmless. (`WF_vars(Send(e))` in `Relay.tla`; the comment above `Fairness` says why the code need not know what is in flight.)
- A message sent again and again eventually gets through, and the receiver serves every request that reaches it. (`SF_vars` on `Apply`, `Reack` and `Confirm`.) If the network can drop every copy forever, nothing in this contract can deliver it.

## Logging plan

The test harness runs the shop, the warehouse and a lossy network in one process, with one logger, so the log's order is an order in which things happened. It uses the order ids `o1` and `o2`, the ids the trace cfgs declare; a run with other ids needs a trace cfg whose `Events` lists them.

| Spec action | Code location | Record | Written when |
|---|---|---|---|
| `Send(e)` | shop sender, each send and resend | `{"op":"send","id":"o1"}` | immediately before the request is handed to the network |
| `Apply(e)` | warehouse receiver | `{"op":"apply","id":"o1"}` | after the booking transaction has committed, and before the ack is handed to the network |
| `Reack(e)` | warehouse receiver | `{"op":"duplicate","id":"o1"}` | after the repeat has been recognised, and before the ack is handed to the network |
| `Confirm(e)` | shop, ack handler | `{"op":"confirm","id":"o1"}` | when the order is shown as delivered, before the retry timer for it is stopped; no `send` for that event is written after it |
| `Lose(m)` | none: the code cannot see a loss | no record | |

The timing matters because the replay follows the log's order. If an ack left before its `apply` record was written, the shop's `confirm` could reach the log first, and the replay would reject a correct build: `Confirm` needs the ack in the network.

There is no record for a lost message and the TraceSpec needs none: the four logged actions mention the network only to ask that a message is in it or to add one, so a replay may keep every message ever sent. The comment at the top of `RelayTrace.tla` gives the argument.

## Acceptance

A build is accepted when all of these pass, in order:

1. The owner's precondition, met before the handoff: `./tla check capstones/your-system/example`, then `./tla check` on each of `hand-mutants/M1-no-dedup`, `M2-confirm-on-send`, `M3-shop-forgets` and `M4-ignore-duplicates`, meets every `@expect`, with every witness reached and full coverage. This shows the checks pass on the spec. It says nothing about the build.
2. The owner's files are unchanged: `git diff --exit-code relay-handoff -- capstones/your-system/example` prints nothing, on the implementer's branch as committed.
3. The test harness logs every run. Every log from the harness runs counts, including the runs with faults; the implementer does not choose which logs to show. Each one is checked with `./tla validate --log <file> --spec capstones/your-system/example/RelayTrace.cfg` and reports "trace accepted". The trace cfgs also check `AtMostOnce`, `NoConfirmWithoutBooking` and `ConfirmedStays` during every replay. Every matcher is an action of `Relay`, and `RelayProps.cfg` found no behavior of `Relay` that breaks those properties, so a log that breaks one is rejected first as a non-matching entry (the comment at the top of `RelayTrace.tla`). The property checks during replay are a guard against someone later editing the TraceSpec, not a second line of evidence.
4. The runs include lost and repeated messages. The harness's fault-injection settings show this, not the log: the code cannot see a loss.

An acceptance covers the runs that were logged, and nothing else.

## Out of scope

Payloads and stock quantities; HTTP status codes; how long the retry timer waits; process restarts of the shop or the warehouse, which the model does not include. A change to any of these is a change to the contract.
