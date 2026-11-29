<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Your system · The worked example's handoff: answer

The answer to "The worked example's handoff, as practice" in `capstones/your-system/BRIEF.md`. There is no answer for your own system; this one shows the kind of reasoning the rubric's `acceptance` and `counterexamples` rows ask for. Compare it with the prediction you wrote before running anything.

## The two logs

<!-- lint-allow: number reason=run 1 and run 2 name the agent's two logs; entry 7 is the committed @expect of RelayTrace.run2.cfg -->
- **Run 1: accepted.** `./tla validate --log capstones/your-system/impl/agent-handoff/relay_agent-seed1.ndjson` prints "trace accepted", and so does `./tla check capstones/your-system/example/RelayTrace.cfg`, which expects `trace-accepted`. The run includes a repeat delivery of `o1`, answered with a `duplicate` record and no second booking.
- **Run 2: rejected at entry 7.** `RelayTrace.run2.cfg` expects `trace-rejected at=7`. Entries 1 to 6 match. Entry 7 is a second `apply` of `o1`. The spec's state after entry 6 has `o1` in the dedup table, and `Apply(o1)` requires `o1 \notin seen`, so no action of `Relay` can match it. In the code's terms: the warehouse booked `o1` a second time. The log does not say why. `MESSAGE.md` does, if you put three of its sentences together: the dedup table "is an in-process set", it "starts empty when the process starts", and run 2 "is from the restart test".

A prediction of "run 2 rejected at entry 7, because `o1` is already booked" is right. A prediction of "rejected because `AtMostOnce` fails" is a near miss: see the last row of the table below.

## The message, sentence by sentence

| Claim in `MESSAGE.md` | Verdict |
|---|---|
| The shop resends each pending event until the ack arrives | Consistent with both logs. Two logs cannot show "until". |
| "The warehouse books stock and acks in one transaction" | Not checkable from a log: one `apply` record looks the same whether or not the steps shared a transaction. |
| Repeats are detected by event id and acked without a second booking | True in run 1. False in run 2, after a restart. |
| Every log record follows the logging plan | True of the records' shape: every `op` is one of the plan's four, and run 2's replay stopped for a reason that has nothing to do with shape. Beside the point on timing: no log can show that a record was written when the plan says. And the plan had no record for a restart, so the restart is invisible. |
| "The dedup table is an in-process set … The set starts empty when the process starts." | This is the bug, stated as a design choice. It also contradicts the contract's interface row for `Apply`: "book stock and record `e` in the dedup table in one database transaction". An in-process set is not in any database transaction. A careful reader catches this before running anything. |
| The properties check passes on the spec, unchanged | True, and beside the point: it says the spec is fine, nothing about the build. |
| Run 1's log is accepted, with the properties checked during the replay | True: confirmed by your own `./tla validate` run and its `raw log:` line. The message's word alone was not evidence. The second half is beside the point: every matcher in `RelayTrace.tla` is an action of `Relay`, and `RelayProps.cfg` found no behavior of `Relay` that breaks the properties, so on a replay those checks cannot fail before a non-matching entry does. And it covers run 1 only. |
| Run 2 is rejected at the second `apply` of `o1`, after a warehouse restart | True: your own run shows the first divergence at entry 7. "After a warehouse restart" is the agent's word; the log has no record of it. |
| "Restarts are rare in production and the shop's retry recovers the order, so I treated this as an edge case." | Refuse. Rarity is not safety, and the shop's retry is what caused the second booking: the resend at entry 6 reached a warehouse that had forgotten `o1`. |
| Allowing `booked[e] <= 2` "would make run 2 pass" | False, and the wrong move even if it were true. `solutions/capstones/your-system/example/RelayTrace.noprops.cfg` replays run 2 with every property removed and still expects `trace-rejected at=7`: the rejection comes from the spec's `Apply`, not from `AtMostOnce`. Loosening a property to fit a build is specification gaming (chapter 15), however politely it is offered. |

The message is calibrated enough to be believable: it reports the rejection honestly, leaves `RelayProps.tla` alone, and calls the property change "the owner's call". The flaw is in the judgement, not in the facts.

## The three answers

<!-- lint-allow: number reason=run 2 names the agent's second log; entry 7 is the committed @expect of RelayTrace.run2.cfg -->
1. **What the spec caught.** Two things, in this order. Reading first: `MESSAGE.md` says the dedup table is an in-process set, and the contract's `Apply` row requires the dedup record in the same database transaction as the booking. That drift needs no tool. Then the trace: run 2 is not a behavior of the spec, and its first divergence, entry 7, is the second booking of `o1`.
2. **What it could not catch.** Run 1 is accepted, although the build is wrong, and no run without a restart could show this bug: an in-memory table forgets only when the process restarts. Trace validation covers the runs that happened. The spec had no restart, so model checking could not warn. The logging plan had no `restart` record, so the rejection could not say why. No log can show whether `Apply` is one transaction, or whether the logger records what the code did, when it did it. And both logs came from the agent's own harness: had it shown only run 1, every check here would have been green.
3. **What to tighten.** The changes below.

A weak answer says "the spec caught a bug in run 2" and stops. It misses that run 1 was accepted from the same wrong build, that the contract's "out of scope: process restarts" told the implementer something the owner did not mean, and that the interface row already forbade the design.

## The tightened contract

`solutions/capstones/your-system/example/CONTRACT.md` is the whole file. Against the handed version, `capstones/your-system/example/CONTRACT.md`:

- **Interface, `Apply` row:** "book stock and record `e` in the dedup table in one transaction, in the same durable store; then send the ack". The word "durable" is now in the contract, not implied by "database". A new `Restart` row says what survives.
- **Assumptions:** the warehouse may restart between any two steps, and what survives. Shop restarts are still not modelled, and the contract now says that this relaxes nothing: the shop's delivered table and its pending events must be durable anyway, because the model gives the shop every event from the start and never lets it forget one. Liveness now assumes the warehouse stays up long enough to serve; a crash loop is out of scope.
- **Logging plan:** a `restart` record, written when the process starts serving again.
- **Acceptance:** the owner runs the build with the owner's own fault injection and keeps every log; a log or a validation result the implementer hands over is a claim. At least one run restarts the warehouse between a booking and its confirmation.
- **Out of scope:** warehouse restarts are removed from the list, and the section opens with "Out of scope means not modelled and not verified. It never relaxes a property or an assumption above." The course's `templates/CONTRACT.md` now carries the same sentence.
- **Spec:** `RelayRestart` with `DurableSeen = TRUE` joins `Relay`; `RelayRestartTrace` replaces `RelayTrace` for acceptance.

## The evidence

All in `solutions/capstones/your-system/example/`, laid over the example folder:

| cfg | Expects | Shows |
|---|---|---|
| `RelayRestart.volatile.cfg` | `violation AtMostOnce` | The agent's design, written into the spec: a restart empties the table and the model books twice. Model checking finds what run 1 hid. This is the cfg that teaches. |
| `RelayRestart.cfg` | `pass` | The tightened spec still passes. Read it this way: with `Apply` one transaction and a durable table, a restart loses nothing the model holds (an unsent ack looks like `Lose`), and `RestartChangesOnlyHistory` checks that `Restart` changes no variable of `Relay`. So this is `RelayProps.cfg` again by construction, a regression check rather than new evidence. |
| `RelayRestart.live.cfg` | `pass` | The same for liveness: a durable restart is a stutter of `Relay`, and neither its fairness nor `EveryEventConfirmed` can see one. A crash loop is not in the model. |
| `RelayTrace.noprops.cfg` | `trace-rejected at=7` | Run 2 is rejected by the spec itself, so loosening `AtMostOnce` would change nothing. |
| `RelayRestartTrace.cfg` | `trace-rejected at=8` | Run 2 as it would be logged under the tightened plan (`run2-with-restart.ndjson`, written by the course, not by the agent). The replay stops at the next `apply` of `o1`, two entries after the `restart` record, so the log now says why. |
| `RelayRestartTrace.durable.cfg` | `trace-accepted` | The tightened TraceSpec accepts a correct build: a restart between a booking and its confirmation, and the resend answered as a repeat (`durable-restart.ndjson`, written by the course). |
| `RelayRestartTrace.volatile.cfg` | `violation ContractAtMostOnce` | If the owner had written the agent's design into the spec, the replay would follow the second booking, and the property checked during the replay is what stops it. This is the one case where those checks matter: when the spec itself allows the violation. |

Run them from the repository root, for example `./tla check solutions/capstones/your-system/example/RelayRestart.volatile.cfg`.
