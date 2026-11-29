<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Memo: the webhook relay

**To:** a sceptical teammate. **About:** what the model of the relay tells us, and what it does not.

## The claim

In a model with three order events and a network that loses, repeats and reorders anything, TLC found no behavior that books stock twice, confirms an order before booking it, or takes a delivery back (`RelayProps.cfg`), and no step that the promise "booked once, then delivered" forbids (`MCRelay.cfg`). Under stated fairness (a retry timer that never gives up; a network that lets a message through if it is sent often enough), it found no behavior in which an order stays pending forever (`RelayProps.live.cfg`, and the promise's own liveness in `MCRelay.live.cfg`). A claim about a model, not the code.

## What the model found

**Receives need strong fairness; resends need only weak.** If the network may drop each copy, a receive is possible only now and then, and weak fairness never forces it (`RelayWeakFair.cfg`).

**Acking a repeat is about liveness.** A warehouse that drops repeats passes every safety check; once an ack is lost, nobody answers the resends (`hand-mutants/M4-ignore-duplicates`).

## The handoff

The course's canned agent handoff (`impl/agent-handoff/`, curated): a summary and two logs.

1. **What the spec caught.** Before running anything: the summary says the dedup table is an in-process set, and the contract's `Apply` row puts it in the booking's transaction. Then the replay: run 1 accepted, run 2 rejected at entry 7, a second `apply` of `o1` (`RelayTrace.run2.cfg`). The agent suggested allowing two bookings; with every property removed, run 2 is still rejected there (`RelayTrace.noprops.cfg`).
2. **What it could not catch.** Run 1 passes. No run without a restart could show this bug: an in-memory table forgets only when the process restarts. The spec had no restarts, the log no `restart` record, and both logs came from the agent's own harness. My contract listed restarts as "out of scope", meaning "not modelled"; the agent read "not required".
3. **What I tightened.** The spec has restarts: an in-memory table books twice (`RelayRestart.volatile.cfg`); a durable one passes, for safety and liveness, by construction once `Apply` is atomic. The contract says "durable", defines "out of scope", logs `restart`, and accepts only logs from my own runs, one with a restart. The course's rewrite of run 2 is then rejected at the next `apply` of `o1`, two entries after the restart (`RelayRestartTrace.cfg`); a correct build's log is accepted (`RelayRestartTrace.durable.cfg`). All in `solutions/capstones/your-system/example/`.

## What to believe, and what not

From the [evidence table](../../../chapters/12-state-space-and-evidence/lessons/06-choosing-your-evidence.md):

| Method | Covered here | Bound it leaves |
|---|---|---|
| TLC BFS | the relay with three events, with and without restarts | three events (argued in `DECISIONS.md`); instant restarts only |
| Trace validation | the agent's two logs | those runs and the four logged operations |

Believe, of the design: no double booking and no early confirmation under loss, repetition, reordering and warehouse restarts with a durable dedup table, and every order delivered as long as the warehouse stays up long enough to serve. Of the agent's build: nothing until it passes the tightened acceptance. Nothing about shop restarts, poison events, crash loops, quantities or speed.

The likeliest production failure the model cannot see: booking and dedup record committed in two transactions in the same durable store, the booking first, with a crash between them. The redelivery is booked again, the log can show a single `apply`, and every check here stays green.
