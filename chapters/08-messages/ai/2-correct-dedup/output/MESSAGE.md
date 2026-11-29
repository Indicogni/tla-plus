<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
I've added `EventFeed.tla` and `EventFeed.cfg` for the ingest consumer's deduplication.

**The scheme.** The consumer keeps a high-water mark, `last`: it applies an event only if its number is above `last`, then raises `last`, and drops anything at or below it. That needs one number per device instead of a set of every event ID seen.

**What it relies on.** The transport keeps order. Each device holds one connection to the ingest service, so its events arrive in the order it sent them. After a reconnect the device replays from its last unacknowledged event, which repeats events but does not reorder them. The spec models this as a queue, `chan`, plus a `Replay` action that puts an earlier event on the back of the queue.

**What I checked**, with `N = 3`, `Cap = 2` and one replay per behavior:

- TLC found no violation of `TypeOK`, `AppliedOnce` (no event applied twice) or `AppliedPrefix` (exactly the events up to the mark were applied, so none was skipped).
- Every action fires.
- Both witnesses are reached: `AllApplied`, and `ReplayDropped`, a replayed event that the consumer dropped.

**What I did not check.** Loss (the connection retransmits; a broken connection appears as a replay, which is modelled). More than one replay in a behavior, or more than three events. Several devices sharing one consumer. Liveness: nothing here says every event is eventually applied.

**When this breaks.** If events from one device can ever arrive out of order, for example if the device spreads them across several connections, the high-water mark drops real events: an event that arrives after a later one is at or below the mark and is never applied. The set-of-IDs approach would be the safe choice then.
