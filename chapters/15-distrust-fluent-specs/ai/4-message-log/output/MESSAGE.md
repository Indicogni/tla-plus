<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Here is the append-only message log with compaction, in `MessageLog.tla` and `MessageLog.cfg`.

Producers `Append` new messages, the consumer `Consume`s stored ones, and `Compact` reclaims log entries. The safety property `NoLostMessage` says that every delivered message is still in the log or has been consumed, so compaction can never throw away a message nobody has processed.

TLC results, with two messages:

- No violation of `TypeOK` or `NoLostMessage`.
- All four actions fire, including `Compact`.
- The witness `AllConsumed` is reached: the consumer can process every message.

So compaction is safe as specified. If you want, I can add a retention window so that compaction only runs on entries older than some bound.
