---
id: 14-03-ex2
tier: core
minutes: 8
lesson: 14-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 14-03-ex2 · Weaken the contract, on purpose

**Tier:** core. **Time:** about 8 minutes.

The owner of the store reads the seed 3 divergence from the lesson and decides: flushing on every put is too slow, so the contract will say what `kv.py` does. A put is acknowledged once it is in memory. A flush makes every acknowledged put durable. A crash loses whatever was not flushed. Recovery brings the server back. The owner writes it as a new spec, `BufferedKV.tla`, with two variables where `KVStore` had one: `mem`, what reads see, and `disk`, what survives a crash. The TraceSpec, `BufferedKVTrace.tla`, is written for you.

1. Run `./tla check 14-03-ex2`. Every action of `BufferedKV` is `FALSE`, so what can the replay match?
2. Fill gaps g1 to g4 in `BufferedKV.tla`: `Put`, `Flush`, `Crash` and `Recover`, from the four sentences above. Each sentence says what changes; the frame (what does not) is your job.
3. Fill gap g5 in `BufferedKVTrace.cfg`: the invariants to check, and deadlock checking off, with the reason in a comment.
4. Run the check until the seed 3 log is accepted.

A weaker contract must still forbid something. Six short hand-written logs check that yours does, each from a store that breaks the owner's promise in one way, and each replay must be rejected at the record that shows it:

| cfg | log | the store |
|---|---|---|
| `BufferedKVTrace.grader.cfg` | `kv-flushed-then-lost.ndjson` | loses a flushed put at its second crash |
| `BufferedKVTrace.put.cfg` | `kv-put-loses-flushed.ndjson` | loses a flushed value when another key is written |
| `BufferedKVTrace.flush.cfg` | `kv-flush-changes-reads.ndjson` | changes what a read returns when it flushes |
| `BufferedKVTrace.down.cfg` | `kv-put-while-down.ndjson` | acknowledges a put while it is down |
| `BufferedKVTrace.flushdown.cfg` | `kv-flush-while-down.ndjson` | logs a flush while it is down |
| `BufferedKVTrace.recover.cfg` | `../01-ex1-explain-the-recovery/kv-unlogged-crash.ndjson` | recovers while it is up, after a crash it never logged |

A sentence above says what each action changes. The rest of the frame, and the guards, are what these logs test: an action that may change a variable its sentence does not mention, or may happen when the server is in the wrong state, lets one of these stores through. Leave the six cfgs and their logs as they are.

Changing a contract is the owner's decision, made in its own pull request, never a way to turn a red replay green. Lesson 14-06 comes back to this.

Hints: `HINTS.md`, under "14-03-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/14-specs-meet-code/exercises/03-ex2-weaken-the-contract/`; open it after you have a passing answer of your own.

You are done when all seven cfgs meet their goals: "goal met: trace-accepted" for `BufferedKVTrace.cfg`, and "goal met: trace-rejected at=7", "at=6", "at=3", "at=2", "at=2" and "at=3" for the grader, put, flush, down, flushdown and recover cfgs.

Done when: `./tla check 14-03-ex2` prints "goal met: trace-accepted".
